// SPDX-License-Identifier: GPL-2.0-only
/* Copyright (c) 2016 Samsung Electronics Co., Ltd. */
/* SPI infrared transmitter with Xiaomi and rc-core userspace interfaces. */

#include <linux/compat.h>
#include <linux/fs.h>
#include <linux/kref.h>
#include <linux/math.h>
#include <linux/miscdevice.h>
#include <linux/module.h>
#include <linux/mutex.h>
#include <linux/of.h>
#include <linux/regulator/consumer.h>
#include <linux/slab.h>
#include <linux/spi/spi.h>
#include <linux/uaccess.h>
#include <uapi/linux/lirc.h>
#include <media/rc-core.h>

#define IR_SPI_DEFAULT_FREQUENCY 1920000
#define IR_SPI_BITS_PER_WORD 32
#define IR_SPI_MAX_BUFFER 150000
#define IR_SPI_RC_FREQUENCY 38000
#define IR_SPI_RC_MAX_WORDS 32768

struct ir_spi_data {
	struct miscdevice miscdev;
	struct spi_device *spi;
	struct rc_dev *rc;
	struct regulator *regulator;
	/* Serializes both interfaces, their configuration and removal. */
	struct mutex lock;
	struct kref refcount;
	size_t transfer_len;
	unsigned int users;
	bool removed;
	bool negated;
	u32 carrier;
	u16 pulse;
	u16 space;
};

/* Both callers hold lock until the synchronous transfer finishes. */
static int ir_spi_transmit(struct ir_spi_data *idata,
			   struct spi_transfer *xfer)
{
	int ret;

	lockdep_assert_held(&idata->lock);
	if (idata->removed)
		return -ENODEV;

	if (idata->regulator) {
		ret = regulator_enable(idata->regulator);
		if (ret)
			return ret;
	}

	ret = spi_sync_transfer(idata->spi, xfer, 1);
	if (idata->regulator)
		regulator_disable(idata->regulator);
	return ret;
}

static int ir_spi_rc_carrier(struct rc_dev *rc, u32 carrier)
{
	struct ir_spi_data *idata = rc->priv;
	int ret = 0;

	if (!carrier || carrier > idata->spi->max_speed_hz / 16)
		return -EINVAL;

	mutex_lock(&idata->lock);
	if (idata->removed)
		ret = -ENODEV;
	else
		idata->carrier = carrier;
	mutex_unlock(&idata->lock);
	return ret;
}

static int ir_spi_rc_duty(struct rc_dev *rc, u32 duty)
{
	struct ir_spi_data *idata = rc->priv;
	int ret = 0;

	if (!duty || duty > 100)
		return -EINVAL;

	mutex_lock(&idata->lock);
	if (idata->removed) {
		ret = -ENODEV;
	} else {
		idata->pulse = GENMASK(duty * 15 / 100, 0);
		idata->space = 0;
		if (idata->negated) {
			idata->pulse = ~idata->pulse;
			idata->space = 0xffff;
		}
	}
	mutex_unlock(&idata->lock);
	return ret;
}

static int ir_spi_rc_tx(struct rc_dev *rc, unsigned int *durations,
			unsigned int count)
{
	struct ir_spi_data *idata = rc->priv;
	struct spi_transfer xfer = { };
	unsigned int i, j, len = 0;
	u16 *buf;
	int ret;

	if (!count)
		return -EINVAL;
	buf = kmalloc_array(IR_SPI_RC_MAX_WORDS, sizeof(*buf), GFP_KERNEL);
	if (!buf)
		return -ENOMEM;

	mutex_lock(&idata->lock);
	if (idata->removed) {
		ret = -ENODEV;
		goto out_unlock;
	}

	for (i = 0; i < count; i++) {
		u64 periods = DIV_ROUND_CLOSEST_ULL((u64)durations[i] *
						  idata->carrier, 1000000);
		u16 value = i % 2 ? idata->space : idata->pulse;

		if (periods > IR_SPI_RC_MAX_WORDS - len) {
			ret = -EINVAL;
			goto out_unlock;
		}
		for (j = 0; j < periods; j++)
			buf[len++] = value;
	}
	if (!len) {
		ret = -EINVAL;
		goto out_unlock;
	}

	/* Keep the upstream byte stream and the controller's default word size. */
	xfer.tx_buf = buf;
	xfer.len = len * sizeof(*buf);
	xfer.speed_hz = idata->carrier * 16;
	ret = ir_spi_transmit(idata, &xfer);
	if (!ret)
		ret = count;
out_unlock:
	mutex_unlock(&idata->lock);
	kfree(buf);
	return ret;
}

static void ir_spi_free(struct kref *ref)
{
	struct ir_spi_data *idata = container_of(ref, struct ir_spi_data,
						   refcount);

	kfree(idata);
}

static int ir_spi_open(struct inode *inode, struct file *file)
{
	struct miscdevice *miscdev = file->private_data;
	struct ir_spi_data *idata = container_of(miscdev, struct ir_spi_data,
						   miscdev);
	int ret = 0;

	mutex_lock(&idata->lock);
	if (idata->removed) {
		ret = -ENODEV;
	} else {
		kref_get(&idata->refcount);
		idata->users++;
		file->private_data = idata;
	}
	mutex_unlock(&idata->lock);
	return ret;
}

static int ir_spi_release(struct inode *inode, struct file *file)
{
	struct ir_spi_data *idata = file->private_data;

	mutex_lock(&idata->lock);
	if (!--idata->users)
		idata->transfer_len = 0;
	mutex_unlock(&idata->lock);
	kref_put(&idata->refcount, ir_spi_free);
	return 0;
}

static ssize_t ir_spi_write(struct file *file, const char __user *user_buf,
			    size_t len, loff_t *offset)
{
	struct ir_spi_data *idata = file->private_data;
	struct spi_transfer xfer = {
		.speed_hz = IR_SPI_DEFAULT_FREQUENCY,
		.bits_per_word = IR_SPI_BITS_PER_WORD,
	};
	u8 *buf;
	int ret;

	if (!len || len > IR_SPI_MAX_BUFFER || (len % sizeof(u32)))
		return -EINVAL;

	buf = memdup_user(user_buf, len);
	if (IS_ERR(buf))
		return PTR_ERR(buf);

	mutex_lock(&idata->lock);
	if (idata->removed) {
		ret = -ENODEV;
	} else if (idata->transfer_len && idata->transfer_len != len) {
		ret = -EINVAL;
	} else {
		xfer.tx_buf = buf;
		xfer.len = len;
		ret = ir_spi_transmit(idata, &xfer);
	}
	mutex_unlock(&idata->lock);
	kfree(buf);

	return ret ? ret : len;
}

static long ir_spi_ioctl(struct file *file, unsigned int cmd,
			 unsigned long arg)
{
	struct ir_spi_data *idata = file->private_data;
	u32 len;
	int ret = 0;

	if (cmd != LIRC_SET_SEND_MODE)
		return -EINVAL;
	if (get_user(len, (u32 __user *)arg))
		return -EFAULT;
	if (len > IR_SPI_MAX_BUFFER || (len % sizeof(u32)))
		return -EINVAL;

	mutex_lock(&idata->lock);
	if (idata->removed)
		ret = -ENODEV;
	else
		idata->transfer_len = len;
	mutex_unlock(&idata->lock);
	return ret;
}

static const struct file_operations ir_spi_fops = {
	.owner = THIS_MODULE,
	.open = ir_spi_open,
	.release = ir_spi_release,
	.write = ir_spi_write,
	.unlocked_ioctl = ir_spi_ioctl,
	.compat_ioctl = compat_ptr_ioctl,
	.llseek = noop_llseek,
};

static int ir_spi_probe(struct spi_device *spi)
{
	struct ir_spi_data *idata;
	u8 duty;
	int ret;

	idata = kzalloc(sizeof(*idata), GFP_KERNEL);
	if (!idata)
		return -ENOMEM;

	idata->spi = spi;
	mutex_init(&idata->lock);
	kref_init(&idata->refcount);
	idata->regulator = devm_regulator_get_optional(&spi->dev, "irda_regulator");
	if (IS_ERR(idata->regulator)) {
		ret = PTR_ERR(idata->regulator);
		if (ret != -ENODEV)
			goto err_put;
		idata->regulator = NULL;
	}

	idata->rc = rc_allocate_device(RC_DRIVER_IR_RAW_TX);
	if (!idata->rc) {
		ret = -ENOMEM;
		goto err_put;
	}
	idata->rc->dev.parent = &spi->dev;
	idata->rc->device_name = "SPI IR";
	idata->rc->driver_name = "ir-spi";
	idata->rc->priv = idata;
	idata->rc->tx_ir = ir_spi_rc_tx;
	idata->rc->s_tx_carrier = ir_spi_rc_carrier;
	idata->rc->s_tx_duty_cycle = ir_spi_rc_duty;
	idata->negated = of_property_read_bool(spi->dev.of_node, "led-active-low");
	idata->carrier = IR_SPI_RC_FREQUENCY;
	if (of_property_read_u8(spi->dev.of_node, "duty-cycle", &duty))
		duty = 50;
	ret = ir_spi_rc_duty(idata->rc, duty);
	if (ret)
		goto err_free_rc;

	ret = rc_register_device(idata->rc);
	if (ret)
		goto err_free_rc;

	idata->miscdev.minor = MISC_DYNAMIC_MINOR;
	idata->miscdev.name = "ir_spi";
	idata->miscdev.fops = &ir_spi_fops;
	idata->miscdev.parent = &spi->dev;
	idata->miscdev.mode = 0666;
	spi_set_drvdata(spi, idata);

	ret = misc_register(&idata->miscdev);
	if (ret)
		goto err_unregister_rc;
	return 0;

err_unregister_rc:
	/* Drain rc-core callbacks without holding lock, avoiding lock inversion. */
	mutex_lock(&idata->lock);
	idata->removed = true;
	mutex_unlock(&idata->lock);
	rc_unregister_device(idata->rc);
	goto err_put;
err_free_rc:
	rc_free_device(idata->rc);
err_put:
	spi_set_drvdata(spi, NULL);
	kref_put(&idata->refcount, ir_spi_free);
	return ret;
}

static void ir_spi_remove(struct spi_device *spi)
{
	struct ir_spi_data *idata = spi_get_drvdata(spi);

	misc_deregister(&idata->miscdev);
	mutex_lock(&idata->lock);
	idata->removed = true;
	mutex_unlock(&idata->lock);
	rc_unregister_device(idata->rc);
	spi_set_drvdata(spi, NULL);
	kref_put(&idata->refcount, ir_spi_free);
}

static const struct of_device_id ir_spi_of_match[] = {
	{ .compatible = "ir-spi" },
	{ .compatible = "ir-spi-led" },
	{ }
};
MODULE_DEVICE_TABLE(of, ir_spi_of_match);

static const struct spi_device_id ir_spi_ids[] = {
	{ "ir-spi" },
	{ "ir-spi-led" },
	{ }
};
MODULE_DEVICE_TABLE(spi, ir_spi_ids);

static struct spi_driver ir_spi_driver = {
	.probe = ir_spi_probe,
	.remove = ir_spi_remove,
	.id_table = ir_spi_ids,
	.driver = {
		.name = "ir-spi",
		.of_match_table = ir_spi_of_match,
	},
};
module_spi_driver(ir_spi_driver);

MODULE_DESCRIPTION("SPI infrared transmitter with Xiaomi and LIRC interfaces");
MODULE_LICENSE("GPL");

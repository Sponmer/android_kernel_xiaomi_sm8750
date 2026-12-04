// SPDX-License-Identifier: GPL-2.0-only
/*
 * Dump display support
 *
 * Copyright (C) 2024.
 */
#define pr_fmt(fmt) KBUILD_MODNAME ": " fmt

#include <linux/io.h>
#include <linux/init.h>
#include <linux/printk.h>
#include <linux/slab.h>
#include <linux/stacktrace.h>
#include <linux/sizes.h>
#include <linux/panic_notifier.h>
#include <linux/platform_device.h>
#include <linux/module.h>
#include <linux/mod_devicetable.h>
#include <asm/stacktrace.h>

#define CRASH_RECORD_MAGIC 0x12345678
#define TRACE_INFO_SIZE 2044

struct crash_info {
	unsigned int magic;
	char back_trace[TRACE_INFO_SIZE];
};

struct dump_display {
	struct crash_info __iomem *base;
	struct notifier_block panic_nb;
};

int trace_snprint(char *buf, size_t size, const unsigned long *entries,
			unsigned int nr_entries)
{
	unsigned int i, total = 0;

	if (!entries || !size)
		return 0;

	for (i = 0; i < nr_entries; i++) {
		if (total >= size - 1)
			break;
		total += scnprintf(buf + total, size - total, "\n\r%pS", (void *)entries[i]);
	}

	total += scnprintf(buf + total, size - total, "\n\rcomm:%s", current->comm);
	return total;
}

static int set_backtrace_msg(struct notifier_block *self, unsigned long v, void *p)
{
	struct dump_display *display = container_of(self, struct dump_display,
						  panic_nb);
	unsigned int nr_entries;
	unsigned long entries[30] = {0};
	char *trace_record;

	nr_entries = stack_trace_save(entries,  ARRAY_SIZE(entries), 2);
	if (!nr_entries)
		return 0;

	trace_record = kzalloc(TRACE_INFO_SIZE, GFP_ATOMIC);
	if (!trace_record)
		return 0;

	trace_snprint(trace_record, TRACE_INFO_SIZE, entries, nr_entries);
	memcpy_toio(display->base->back_trace, trace_record, TRACE_INFO_SIZE);

	kfree(trace_record);
	return 0;
}

static int dump_display_probe(struct platform_device *pdev)
{
	static const char unknown_info[] = "UNKNOWN";
	struct dump_display *display;
	struct resource *res;
	int ret;

	res = platform_get_resource(pdev, IORESOURCE_MEM, 0);
	if (!res || resource_size(res) < sizeof(struct crash_info))
		return -EINVAL;

	display = devm_kzalloc(&pdev->dev, sizeof(*display), GFP_KERNEL);
	if (!display)
		return -ENOMEM;

	display->base = devm_ioremap(&pdev->dev, res->start, resource_size(res));
	if (!display->base)
		return -EIO;

	memset_io(display->base, 0, resource_size(res));
	writel(CRASH_RECORD_MAGIC, &display->base->magic);
	memcpy_toio(display->base->back_trace, unknown_info, sizeof(unknown_info));

	display->panic_nb.notifier_call = set_backtrace_msg;
	ret = atomic_notifier_chain_register(&panic_notifier_list,
					     &display->panic_nb);
	if (ret)
		return ret;

	platform_set_drvdata(pdev, display);
	return 0;
}

static int dump_display_remove(struct platform_device *pdev)
{
	struct dump_display *display = platform_get_drvdata(pdev);

	atomic_notifier_chain_unregister(&panic_notifier_list, &display->panic_nb);
	return 0;
}

static const struct of_device_id ddp_match[] = {
	{ .compatible = "xiaomi,dump_display" },
	{}
};

static struct platform_driver dump_display_driver = {
	.probe		= dump_display_probe,
	.remove		= dump_display_remove,
	.driver		= {
		.name = "dump_display",
		.of_match_table	= ddp_match,
	},
};

module_platform_driver(dump_display_driver);
MODULE_LICENSE("GPL v2");

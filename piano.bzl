# SPDX-License-Identifier: GPL-2.0-only
"""Xiaomi Pad 7 Ultra / Pad 8 Pro (piano) device profile on SM8750 (sun)."""

load(":sun.bzl", "define_sun")
load(":xiaomi_sm8750_common.bzl", "xiaomi_sm8750_device")

_PIANO_IN_TREE_MODULES = [
    # keep sorted
    "drivers/firmware/cirrus/cl_dsp-core.ko",
    "drivers/gpio/gpio-mi-t1.ko",
    "drivers/gpio/gpio-tiantong-msc06a.ko",
    "drivers/input/misc/cs40l26_haptic/cs40l26-core.ko",
    "drivers/input/misc/cs40l26_haptic/cs40l26-i2c.ko",
    "drivers/ntag/fm19511/fm_ntag_i2c.ko",
    "drivers/power/supply/mca/mca_hardware_ic/boost_ic/hl7603/hl7603.ko",
    "drivers/power/supply/mca/mca_hardware_ic/charge_pump_ic/sc8581/sc8581.ko",
    "drivers/power/supply/mca/mca_hardware_ic/wireless_ic/nuvolta_1652/nuvolta_1652.ko",
    "drivers/regulator/wl2868c-msc06a-regulator.ko",
    "drivers/usb/gadget/function/usb_f_rndis.ko",
    "drivers/xiaomi/lz4asm/lz4asm.ko",
    "sound/soc/codecs/snd-soc-cs40l26.ko",
    "drivers/media/rc/ir-spi.ko",
    "drivers/mtd/chips/chipreg.ko",
    "drivers/mtd/devices/block2mtd.ko",
    "drivers/mtd/mtd.ko",
    "drivers/mtd/mtd_blkdevs.ko",
    "drivers/mtd/mtdblock.ko",
    "drivers/mtd/mtdoops.ko",
    "drivers/mtd/parsers/ofpart.ko",
    "drivers/power/supply/mca/mca_hardware_ic/fuelgauge_ic/bq27z561/bq27z561.ko",
    "drivers/power/supply/mca/mca_hardware_ic/wireless_ic/sc96231_tx/sc96231_tx_ic.ko",
    "drivers/power/supply/mca/mca_hardware_ic/charge_pump_ic/sc8541/sc8541.ko",
    "drivers/sandbox/rt_mod.ko",
    "drivers/tee/mitee/mitee_dlkm.ko",
    "drivers/tee/tee.ko",
    "drivers/xiaomi/bootmonitor/bootmonitor.ko",
    "drivers/xiaomi/boottime/boottime.ko",
    "drivers/xiaomi/dump_display/dump_display.ko",
    "drivers/xiaomi/keyboard_driver/nanosic_driver.ko",
    "drivers/xiaomi/keyboard_driver/xiaomi_keyboard_driver.ko",
    "drivers/xiaomi/mi_hall/xiaomi_hall.ko",
    "drivers/xiaomi/mi_stack/mi_stack.ko",
    "drivers/xiaomi/mi_trace/mi_trace.ko",
    "drivers/xiaomi/mi_ubt/mi_ubt.ko",
    "drivers/xiaomi/mi_ubt/test/mi_ubt_test.ko",
    "drivers/xiaomi/printk_enhance/printk_enhance.ko",
    "drivers/xiaomi/swinfo/swinfo.ko",
    "fs/netfs/netfs.ko",
    "fs/nls/nls_ucs2_utils.ko",
    "fs/smb/client/cifs.ko",
    "fs/smb/common/cifs_arc4.ko",
    "fs/smb/common/cifs_md4.ko",
    "net/dns_resolver/dns_resolver.ko",
    "net/tls/tls.ko",
]

_PIANO_EXTERNAL_MODULE_TARGETS = [
    # keep sorted
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_camera",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_cameralog",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_cameramsger",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_mi_cam",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:piano_{variant}_fs19xx_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/touch-drivers:piano_{variant}_touch_modules",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/qcacld-3.0:sun_{variant}_qca_cld_peach-v2",
]

PIANO = xiaomi_sm8750_device(
    name = "piano",
    in_tree_modules = _PIANO_IN_TREE_MODULES,
    external_module_targets = _PIANO_EXTERNAL_MODULE_TARGETS,
    build_config_fragments = ["build.config.msm.piano.fragment"],
    modules_list = "modules.list.msm.piano",
)

def define_piano():
    """Keep native Sun labels for companion DDK modules and preparation."""
    define_sun(device = PIANO)

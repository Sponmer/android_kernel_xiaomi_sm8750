# SPDX-License-Identifier: GPL-2.0-only
"""Redmi K90 / POCO F8 Pro (annibale) device profile on SM8750 (sun)."""

load(":sun.bzl", "define_sun")
load(":xiaomi_sm8750_common.bzl", "xiaomi_sm8750_device")

_ANNIBALE_IN_TREE_MODULES = [
    # keep sorted
    "drivers/gpio/gpio-mi-t1.ko",
    "drivers/leds/leds-aw21024.ko",
    "drivers/power/supply/mca/mca_hardware_ic/charge_pump_ic/sc8581/sc8581.ko",
    "drivers/power/supply/mca/mca_hardware_ic/wireless_ic/nuvolta_1652/nuvolta_1652.ko",
    "drivers/power/supply/mca/mca_hardware_ic/wireless_ic/sc96281/sc96281_comp.ko",
    "drivers/xiaomi/lz4asm/lz4asm.ko",
    "drivers/media/rc/ir-spi.ko",
    "drivers/mtd/chips/chipreg.ko",
    "drivers/mtd/devices/block2mtd.ko",
    "drivers/mtd/mtd.ko",
    "drivers/mtd/mtd_blkdevs.ko",
    "drivers/mtd/mtdblock.ko",
    "drivers/mtd/mtdoops.ko",
    "drivers/mtd/parsers/ofpart.ko",
    "drivers/power/supply/mca/mca_hardware_ic/boost_ic/hl7603/hl7603.ko",
    "drivers/power/supply/mca/mca_hardware_ic/fuelgauge_ic/bq27z561/bq27z561.ko",
    "drivers/sandbox/rt_mod.ko",
    "drivers/tee/mitee/mitee_dlkm.ko",
    "drivers/tee/tee.ko",
    "drivers/xiaomi/bootmonitor/bootmonitor.ko",
    "drivers/xiaomi/boottime/boottime.ko",
    "drivers/xiaomi/dump_display/dump_display.ko",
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

_ANNIBALE_EXTERNAL_MODULE_TARGETS = [
    # keep sorted
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_camera",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_cameralog",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_cameramsger",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_mi_cam",
    "//kernel/xiaomi/sm8750-modules/nxp/opensource/driver:sun_{variant}_nxp-nci",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:annibale_{variant}_sia91xx_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:annibale_{variant}_sia91xx_tuning_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/touch-drivers:annibale_{variant}_touch_modules",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/qcacld-3.0:sun_{variant}_qca_cld_kiwi-v2",
]

ANNIBALE = xiaomi_sm8750_device(
    name = "annibale",
    in_tree_modules = _ANNIBALE_IN_TREE_MODULES,
    external_module_targets = _ANNIBALE_EXTERNAL_MODULE_TARGETS,
    build_config_fragments = ["build.config.msm.annibale.fragment"],
    modules_list = "modules.list.msm.annibale",
)

def define_annibale():
    """Keep native Sun labels for companion DDK modules and preparation."""
    define_sun(device = ANNIBALE)

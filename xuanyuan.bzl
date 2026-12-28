# SPDX-License-Identifier: GPL-2.0-only
"""Xiaomi 15 Ultra (xuanyuan) device profile on SM8750 (sun)."""

load(":sun.bzl", "define_sun")
load(":xiaomi_sm8750_common.bzl", "xiaomi_sm8750_device")

_XUANYUAN_IN_TREE_MODULES = [
    # keep sorted
    "drivers/i2c/i2c-dev.ko",
    "drivers/firmware/cirrus/cl_dsp-core.ko",
    "drivers/gpio/gpio-mi-t1.ko",
    "drivers/gpio/gpio-tiantong-msc06a.ko",
    "drivers/input/stmvl53l5/stmvl53l5.ko",
    "drivers/media/rc/ir-spi.ko",
    "drivers/mtd/chips/chipreg.ko",
    "drivers/mtd/devices/block2mtd.ko",
    "drivers/mtd/mtd.ko",
    "drivers/mtd/mtd_blkdevs.ko",
    "drivers/mtd/mtdblock.ko",
    "drivers/mtd/mtdoops.ko",
    "drivers/mtd/parsers/ofpart.ko",
    "drivers/power/supply/mca/mca_hardware_ic/boost_ic/hl7603/hl7603.ko",
    "drivers/power/supply/mca/mca_hardware_ic/charge_pump_ic/sc8581/sc8581.ko",
    "drivers/power/supply/mca/mca_hardware_ic/fuelgauge_ic/bq27z561/bq27z561.ko",
    "drivers/power/supply/mca/mca_hardware_ic/wireless_ic/nuvolta_1652/nuvolta_1652.ko",
    "drivers/regulator/et5907mv-regulator.ko",
    "drivers/regulator/hl7603-regulator.ko",
    "drivers/regulator/wl2868c-msc06a-regulator.ko",
    "drivers/rsmc/rsmc_driver.ko",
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

_XUANYUAN_EXTERNAL_MODULE_TARGETS = [
    # keep sorted
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_camera",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_cameralog",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_cameramsger",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/camera-kernel:sun_{variant}_mi_cam",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:xuanyuan_{variant}_cs35l43_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:xuanyuan_{variant}_tas25xx_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/touch-drivers:xuanyuan_{variant}_touch_modules",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/qcacld-3.0:sun_{variant}_qca_cld_peach-v2",
    "//kernel/xiaomi/sm8750-modules/st/opensource/driver:sun_{variant}_stm_nfc_i2c",
    "//kernel/xiaomi/sm8750-modules/st/opensource/eSE-driver:sun_{variant}_stm_st54se_gpio",
]

XUANYUAN = xiaomi_sm8750_device(
    name = "xuanyuan",
    in_tree_modules = _XUANYUAN_IN_TREE_MODULES,
    external_module_targets = _XUANYUAN_EXTERNAL_MODULE_TARGETS,
    build_config_fragments = ["build.config.msm.xuanyuan.fragment"],
    modules_list = "modules.list.msm.xuanyuan",
)

def define_xuanyuan():
    """Keep native Sun labels for companion DDK modules and preparation."""
    define_sun(device = XUANYUAN)

# SPDX-License-Identifier: GPL-2.0-only
"""Common providers and device factory for Xiaomi SM8750 (sun) targets."""

load(":msm_kernel_extensions.bzl", "get_dtb_list", "get_dtbo_list")

# Shared Xiaomi SM8750 in-tree modules. Hardware IC choices stay in each
# device profile; module availability is separate from load order.
XIAOMI_COMMON_IN_TREE_MODULES = [
    # keep sorted
    "drivers/input/fingerprint/mi_fp/mi_fp.ko",
    "drivers/misc/hwid/hwid.ko",
    "drivers/misc/miev/miev.ko",
    "drivers/power/supply/mca/mca_business/business_battery/mca_business_battery_comp.ko",
    "drivers/power/supply/mca/mca_business/business_charger/mca_business_charger_comp.ko",
    "drivers/power/supply/mca/mca_business/business_misc/mca_business_misc_comp.ko",
    "drivers/power/supply/mca/mca_common/mca_adsp_glink.ko",
    "drivers/power/supply/mca/mca_common/mca_charge_interface.ko",
    "drivers/power/supply/mca/mca_common/mca_charge_mievent.ko",
    "drivers/power/supply/mca/mca_common/mca_common.ko",
    "drivers/power/supply/mca/mca_common/mca_event.ko",
    "drivers/power/supply/mca/mca_common/mca_hwid.ko",
    "drivers/power/supply/mca/mca_common/mca_log.ko",
    "drivers/power/supply/mca/mca_common/mca_parse_dts.ko",
    "drivers/power/supply/mca/mca_common/mca_qcom_panel.ko",
    "drivers/power/supply/mca/mca_common/mca_qcom_smem.ko",
    "drivers/power/supply/mca/mca_common/mca_sysfs.ko",
    "drivers/power/supply/mca/mca_common/mca_workqueue.ko",
    "drivers/power/supply/mca/mca_hardware_monitor/mca_bmd.ko",
    "drivers/power/supply/mca/mca_hardware_monitor/mca_connector_antiburn.ko",
    "drivers/power/supply/mca/mca_hardware_monitor/mca_ibat_ocp_monitor.ko",
    "drivers/power/supply/mca/mca_hardware_monitor/mca_lpd_detect.ko",
    "drivers/power/supply/mca/mca_hardware_monitor/mca_path_control.ko",
    "drivers/power/supply/mca/mca_hardware_monitor/mca_vbat_ovp_monitor.ko",
    "drivers/power/supply/mca/mca_platform/mca_platform_base.ko",
    "drivers/power/supply/mca/mca_platform/mca_platform_bc12_class.ko",
    "drivers/power/supply/mca/mca_platform/mca_platform_buckchg_class.ko",
    "drivers/power/supply/mca/mca_platform/mca_platform_cp_class.ko",
    "drivers/power/supply/mca/mca_platform/mca_platform_fg_ic_ops.ko",
    "drivers/power/supply/mca/mca_platform/mca_platform_loadsw_class.ko",
    "drivers/power/supply/mca/mca_platform/mca_platform_wireless_class.ko",
    "drivers/power/supply/mca/mca_protocol/mca_protocol_class.ko",
    "drivers/power/supply/mca/mca_protocol/protocol_pd/mca_protocol_pd_class.ko",
    "drivers/power/supply/mca/mca_protocol/protocol_pd/qcom_tcpc/qcom_adsp_pd_protocol.ko",
    "drivers/power/supply/mca/mca_protocol/protocol_qc/mca_protocol_qc_class.ko",
    "drivers/power/supply/mca/mca_qcom_subpmic_proxy/mca_qcom_subpmic_proxy.ko",
    "drivers/power/supply/mca/mca_qcom_sysfs/mca_qcom_sysfs.ko",
    "drivers/power/supply/mca/mca_shared_memory/charger_partition.ko",
    "drivers/power/supply/mca/mca_smart_charge/mca_smart_charge.ko",
    "drivers/power/supply/mca/mca_strategy/mca_strategy_class.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_charger/mca_buckchg_jeita.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_charger/mca_charger_thermal.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_charger/mca_strategy_buckchg.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_charger/mca_strategy_quickchg.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_fg/mca_soc_limit.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_fg/mca_strategy_fg_class.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_fg/mca_strategy_fg_comp.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_pd/mca_pd_auth.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_wireless/mca_basic_wireless.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_wireless/mca_quick_wireless.ko",
    "drivers/power/supply/mca/mca_strategy/strategy_wireless/mca_wireless_revchg.ko",
    "drivers/thermal/xiaomi/mi_thermal_interface.ko",
]

XIAOMI_COMMON_EXCLUDED_IN_TREE_MODULES = [
    # keep sorted
    "drivers/power/supply/qti_battery_charger.ko",
]

XIAOMI_COMMON_EXTERNAL_MODULE_TARGETS = [
    # keep sorted
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_adsp_loader_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_audio_pkt_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_audio_prm_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_audpkt_ion_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_gpr_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_hdmi_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_lpass_bt_swr_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_lpass_cdc_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_lpass_cdc_rx_macro_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_lpass_cdc_tx_macro_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_lpass_cdc_va_macro_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_lpass_cdc_wsa2_macro_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_lpass_cdc_wsa_macro_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_machine_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_mbhc_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_pinctrl_lpi_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_q6_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_q6_notifier_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_q6_pdr_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_qmp_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_sdca_registers_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_snd_event_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_spf_core_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_stub_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_swr_ctrl_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_swr_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_swr_dmic_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_swr_haptics_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_tfa98xx_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_typec_analog_acc_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd9378_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd9378_slave_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd938x_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd938x_slave_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd939x_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd939x_slave_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd9xxx_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wcd_core_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wsa883x_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/audio-kernel:sun_{variant}_wsa884x_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/bt-kernel:sun_{variant}_bt_fm_swr",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/bt-kernel:sun_{variant}_btfm_slim_codec",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/bt-kernel:sun_{variant}_btfmcodec",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/bt-kernel:sun_{variant}_btpower",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/bt-kernel:sun_{variant}_radio-i2c-rtc6226-qca",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/data-kernel/drivers/smem-mailbox:sun_{variant}_smem_mailbox",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/dataipa:sun_{variant}_gsim",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/dataipa:sun_{variant}_ipam",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/dataipa:sun_{variant}_ipanetm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/aps:sun_{variant}_aps",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/mem:sun_{variant}_rmnet_mem",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/offload:sun_{variant}_offload",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/perf:sun_{variant}_perf",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/perf_tether:sun_{variant}_perf_tether",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/sch:sun_{variant}_sch",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/shs:sun_{variant}_shs",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet-ext/wlan:sun_{variant}_wlan",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet:sun_{variant}_rmnet_core",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/datarmnet:sun_{variant}_rmnet_ctl",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/display-drivers:sun_{variant}_display_drivers",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/dsp-kernel:sun_{variant}_cdsp-loader",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/dsp-kernel:sun_{variant}_frpc-adsprpc",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/eva-kernel:sun_{variant}_modules",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/graphics-kernel:sun_{variant}_msm_kgsl",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/mm-drivers/hw_fence:sun_{variant}_msm_hw_fence",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/mm-drivers/msm_ext_display:sun_{variant}_msm_ext_display",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/mm-drivers/sync_fence:sun_{variant}_sync_fence",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/mmrm-driver:sun_{variant}_mmrm_driver",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_hdcp_qseecom_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_qce50_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_qcedev-mod_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_qcrypto-msm_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_qrng_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_qseecom_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_smcinvoke_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_smmu_proxy_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/securemsm-kernel:sun_{variant}_tz_log_dlkm",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/spu-kernel:sun_{variant}_spu-drivers",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/synx-kernel:sun_{variant}_modules",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/video-driver:sun_{variant}_video_driver_modules",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/platform:sun_{variant}_cnss2",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/platform:sun_{variant}_cnss_nl",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/platform:sun_{variant}_cnss_plat_ipc_qmi_svc",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/platform:sun_{variant}_cnss_prealloc",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/platform:sun_{variant}_cnss_utils",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/platform:sun_{variant}_icnss2",
    "//kernel/xiaomi/sm8750-modules/qcom/opensource/wlan/platform:sun_{variant}_wlan_firmware_service",
]

def _ensure_unique(items, label, device_name):
    if len(items) != len({item: True for item in items}):
        fail("Duplicate {} in Xiaomi SM8750 device {}".format(label, device_name))

def get_external_module_targets(variant, module_targets = []):
    """Resolve provider templates from the selected Xiaomi device profile."""
    return [label.format(variant = variant) for label in module_targets]

def xiaomi_sm8750_device(
        name,
        in_tree_modules = [],
        excluded_in_tree_modules = [],
        external_module_targets = [],
        build_config_fragments = [],
        modules_list = None,
        dtb_list = None,
        dtbo_list = None):
    """Compose a Xiaomi SM8750 device profile on top of shared providers."""
    modules = XIAOMI_COMMON_IN_TREE_MODULES + in_tree_modules
    excluded = XIAOMI_COMMON_EXCLUDED_IN_TREE_MODULES + excluded_in_tree_modules
    external = XIAOMI_COMMON_EXTERNAL_MODULE_TARGETS + external_module_targets

    _ensure_unique(modules, "in-tree module", name)
    _ensure_unique(excluded, "excluded in-tree module", name)
    _ensure_unique(external, "external provider", name)

    resolved_dtb_list = dtb_list if dtb_list != None else get_dtb_list(name)
    resolved_dtbo_list = dtbo_list if dtbo_list != None else get_dtbo_list(name)

    return struct(
        name = name,
        in_tree_modules = sorted(modules),
        excluded_in_tree_modules = sorted(excluded),
        external_module_targets = sorted(external),
        dtb_list = resolved_dtb_list,
        dtbo_list = resolved_dtbo_list,
        build_config_fragments = list(build_config_fragments),
        modules_list = modules_list,
    )

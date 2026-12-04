# SPDX-License-Identifier: GPL-2.0-only
"""Multi-device registry for Xiaomi SM8750 (sun) kernel targets."""

load(":annibale.bzl", "ANNIBALE")
load(":bixi.bzl", "BIXI")
load(":dada.bzl", "DADA")
load(":haotian.bzl", "HAOTIAN")
load(":miro.bzl", "MIRO")
load(":piano.bzl", "PIANO")
load(":sun.bzl", "define_sun")
load(":warsaw.bzl", "WARSAW")
load(":xuanyuan.bzl", "XUANYUAN")

XIAOMI_SM8750_DEVICES = {
    "annibale": ANNIBALE,
    "bixi": BIXI,
    "dada": DADA,
    "haotian": HAOTIAN,
    "miro": MIRO,
    "piano": PIANO,
    "warsaw": WARSAW,
    "xuanyuan": XUANYUAN,
}

def define_xiaomi_sm8750(device_name = ""):
    """Define the SM8750 kernel build for the selected Xiaomi device."""
    if not device_name:
        fail("XIAOMI_SM8750_DEVICE is not set; pass --repo_env=XIAOMI_SM8750_DEVICE=<device>")
    if device_name not in XIAOMI_SM8750_DEVICES:
        fail("Unknown Xiaomi SM8750 device: {}".format(device_name))
    define_sun(device = XIAOMI_SM8750_DEVICES[device_name])

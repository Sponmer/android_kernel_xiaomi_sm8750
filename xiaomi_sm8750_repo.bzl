# SPDX-License-Identifier: GPL-2.0-only
"""Repository rule exposing the selected Xiaomi SM8750 device to Bazel."""

def _xiaomi_sm8750_device_repo_impl(repository_ctx):
    device = repository_ctx.os.environ.get("XIAOMI_SM8750_DEVICE", "").strip()

    repository_ctx.file("BUILD.bazel", "")
    repository_ctx.file(
        "device.bzl",
        'XIAOMI_SM8750_DEVICE = "{}"\n'.format(device),
    )

xiaomi_sm8750_device_repo = repository_rule(
    implementation = _xiaomi_sm8750_device_repo_impl,
    environ = ["XIAOMI_SM8750_DEVICE"],
    local = True,
)

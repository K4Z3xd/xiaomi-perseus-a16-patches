#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: $0 <path-to-rom-source-root>"
    exit 1
fi

ROM_ROOT="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

declare -A PATCH_MAP=(
    ["01_bionic_madv_wipeonfork.patch"]="bionic"
    ["02_kernel_selinux_avtab_xperms_nlmsg.patch"]="kernel/xiaomi/sdm845"
    ["03_connectivity_bpfloader_k49.patch"]="packages/modules/Connectivity"
    ["04_frameworks_base_bitmap_ashmem_and_appop.patch"]="frameworks/base"
    ["05_frameworks_native_memoryheapbase_k49.patch"]="frameworks/native"
    ["06_system_core_metadata_on_cache.patch"]="system/core"
    ["07_sepolicy_vndr_legacy_um_sdm845.patch"]="device/qcom/sepolicy_vndr/legacy-um"
    ["08_device_xiaomi_perseus.patch"]="device/xiaomi/perseus"
    ["09_device_xiaomi_sdm845-common.patch"]="device/xiaomi/sdm845-common"
    ["10_vendor_xiaomi_sdm845-common_audio_aidl_v4.patch"]="vendor/xiaomi/sdm845-common"
)

for patch in $(ls "$SCRIPT_DIR/patches" | sort); do
    target="${PATCH_MAP[$patch]:-}"
    if [ -z "$target" ]; then
        continue
    fi
    echo "Applying $patch -> $target"
    git -C "$ROM_ROOT/$target" apply --check "$SCRIPT_DIR/patches/$patch" && \
        git -C "$ROM_ROOT/$target" apply "$SCRIPT_DIR/patches/$patch" || \
        echo "  [WARN] $patch already applied or needs manual merge"
done

echo "Copying extra files..."
cp -rv "$SCRIPT_DIR/extra_files/"* "$ROM_ROOT/"
echo "Done! Note: Place Chrome.apk & TrichromeLibrary.apk in device/xiaomi/perseus/prebuilt_apps/GoogleChrome/ if building with ChromePrebuilt."

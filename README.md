# Xiaomi Mi Mix 3 (`perseus`) — Android 16 (AxionOS 16 / LineageOS 23.2) Bring-Up Patches

Complete set of source patches required to build and boot **Android 16 (`BP4A` / AxionOS 16 / LineageOS 23.2)** on **Xiaomi Mi Mix 3 4G (`perseus`, SDM845, Kernel 4.9.337)**.

## Included Patches

| # | Patch | Target Repo | What It Fixes |
| :--- | :--- | :--- | :--- |
| 01 | `01_bionic_madv_wipeonfork.patch` | `bionic` | Ignore `EINVAL` from `madvise(MADV_WIPEONFORK)` on Kernel 4.9 (prevents `arc4random` abort in every binary). |
| 02 | `02_kernel_selinux_avtab_xperms_nlmsg.patch` | `kernel/xiaomi/sdm845` | Remove legacy Android M `avtab` compat path that broke Android 16 `AVTAB_XPERMS_NLMSG` policy loading. |
| 03 | `03_connectivity_bpfloader_k49.patch` | `packages/modules/Connectivity` | Guard `bpfGetNextProgId(0)` with `isAtLeastKernelVersion(4, 14)` so `bpfloader` doesn't exit 32 on Kernel 4.9. |
| 04 | `04_frameworks_base_bitmap_ashmem_and_appop.patch` | `frameworks/base` | Probe `F_SEAL_FUTURE_WRITE` support in `Bitmap.cpp` and fall back to native `ashmem` on Kernel < 5.1 (fixes YouTube/MediaSession playback crashes & Launcher3 Recents crash); guard missing permission in `AppOpService.kt`. |
| 05 | `05_frameworks_native_memoryheapbase_k49.patch` | `frameworks/native` | Fall back cleanly when `F_SEAL_FUTURE_WRITE` returns `EINVAL` on Kernel 4.9. |
| 06 | `06_system_core_metadata_on_cache.patch` | `system/core` | Set `/cache` to `0771` (world-traversable for `zygote` / apps) and create `/cache/metadata/aconfig/{maps,flags,boot}` for devices without a dedicated `/metadata` partition (fixes `aconfigd` & `SystemUI` `MANAGE_SECURE_LOCK_DEVICE`). |
| 07 | `07_sepolicy_vndr_legacy_um_sdm845.patch` | `device/qcom/sepolicy_vndr/legacy-um` | Route `sdm845` to `generic/` sepolicy and comment out 4 undefined `file_contexts` types. |
| 08 | `08_device_xiaomi_perseus.patch` | `device/xiaomi/perseus` | Symlink `/metadata -> /cache/metadata`, adjust `super`/product reserved size, disable `NXP_CORE_STANDBY` to fix NFC `-107` standby resets, tune status bar height (`32dp`) & balanced padding, enable Gboard + Chrome prebuilts. |
| 09 | `09_device_xiaomi_sdm845-common.patch` | `device/xiaomi/sdm845-common` | Disable VINTF kernel version check for 4.9, fix duplicate `file_contexts`/`genfs_contexts`, and add Kernel 4.9 sepolicy rules. |
| 10 | `10_vendor_xiaomi_sdm845-common_audio_aidl_v4.patch` | `vendor/xiaomi/sdm845-common` | Use frozen `android.media.audio.common.types-V4-cpp` for Android 16 compatibility. |

## Usage

```bash
./apply_patches.sh /path/to/rom/source
```

> **Note on Google Chrome Prebuilt:** Large binary APKs (`Chrome.apk` & `TrichromeLibrary.apk`) are excluded from this repository due to GitHub's 100 MB file limit. Place them in `device/xiaomi/perseus/prebuilt_apps/GoogleChrome/` (matching `extra_files/device/xiaomi/perseus/prebuilt_apps/GoogleChrome/Android.bp`), or remove `ChromePrebuilt` from `device/xiaomi/perseus/lineage_perseus.mk` if you prefer the stock browser.

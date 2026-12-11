# TWRP 12.1 Device Tree for Motorola Moto G31 (`coful` / `cofud`)

Device tree for building **TWRP 12.1** (`twrp_coful-eng`) for the **Motorola Moto G31** (MediaTek Helio G85 / `mt6768`), targeting the custom kernel built in [`android_kernel_motorola_coful`](https://github.com/Gamehacker271/android_kernel_motorola_coful).

## Features
- **Boot-as-Recovery (A/B, Dynamic Partitions)** with Boot Header v2 (`32 MiB` `boot` partition limit)
- **LZMA Ramdisk Compression** (`CONFIG_RD_LZMA=y` in the custom kernel) to fit kernel + recovery + TEE blobs inside `33,554,432` bytes
- **Dual `ext4` + `erofs` Support** for `system`, `system_ext`, `vendor`, and `product`
- **Full `/data` FBEv2 + Metadata Decryption** using stock Trustonic TEE (`vendor.trustonic.tee@1.1-service` + `mcDriverDaemon`), Keymaster 4.1 (`android.hardware.keymaster@4.1-service.trustonic`), Gatekeeper 1.0, and `/dev/block/by-name/md_udc`
- **Touchscreen Support** (`sensors_class.ko`, `focaltech_mtk_v2_mmi.ko`, `goodix_mtk_gtx8_mmi.ko`)

## Automated Builds (GitHub Actions)
The workflow in `.github/workflows/build_twrp.yml`:
1. Downloads the latest `Image.gz` asset from [`Gamehacker271/android_kernel_motorola_coful`](https://github.com/Gamehacker271/android_kernel_motorola_coful/releases).
2. Syncs `minimal-manifest-twrp/platform_manifest_twrp_aosp` (`twrp-12.1`).
3. Builds `twrp_coful-eng` (`mka bootimage`).
4. Verifies `boot.img <= 33554432` bytes and publishes `twrp-coful-boot.img` as a GitHub Release & workflow artifact.

## Flashing Instructions
> **Note:** Booting TWRP on `coful` requires a kernel with `CONFIG_RD_LZMA=y` (bundled automatically in CI releases) and disabled AVB (`vbmeta` flashed with `--disable-verity --disable-verification`).

```bash
# Test boot without permanently flashing (if supported by bootloader) or flash to active slot:
fastboot flash boot twrp-coful-boot.img
```

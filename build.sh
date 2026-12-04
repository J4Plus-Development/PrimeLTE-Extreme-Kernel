#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLCHAIN_PREFIX="${CROSS_COMPILE:-arm-linux-androideabi-}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/out}"
PKG_DIR="$ROOT_DIR/anykernel3"
ZIP_NAME="${ZIP_NAME:-AnyKernel3-J4Plus-LOS19.1-Upgrade.zip}"

make -C "$ROOT_DIR" O="$OUT_DIR" ARCH=arm CROSS_COMPILE="$TOOLCHAIN_PREFIX" \
  HOSTCFLAGS="-fcommon -std=gnu11" LOCALVERSION= j4primelte_defconfig

make -C "$ROOT_DIR" O="$OUT_DIR" ARCH=arm CROSS_COMPILE="$TOOLCHAIN_PREFIX" \
  HOSTCFLAGS="-fcommon -std=gnu11" LOCALVERSION= -j"$(nproc)" zImage-dtb modules

BOOT_DIR="$OUT_DIR/arch/arm/boot"
cp -f "$BOOT_DIR/compressed/piggy.gzip" "$BOOT_DIR/Image.gz"
cat "$BOOT_DIR/Image.gz" \
  "$BOOT_DIR/dts/msm8917-sec-j4primelte-sea-open-r01.dtb" \
  "$BOOT_DIR/dts/msm8917-sec-j4primelte-sea-open-r06.dtb" \
  "$BOOT_DIR/dts/msm8917-sec-j4primelte-sea-open-r00.dtb" \
  "$BOOT_DIR/dts/msm8917-sec-j4primelte-sea-open-r02.dtb" \
  "$BOOT_DIR/dts/msm8917-sec-j4primelte-sea-open-r04.dtb" \
  "$BOOT_DIR/dts/msm8917-sec-j4primelte-sea-open-r03.dtb" > "$BOOT_DIR/Image.gz-dtb"

cp -f "$BOOT_DIR/Image.gz-dtb" "$PKG_DIR/Image.gz-dtb"
(
  cd "$PKG_DIR"
  zip -r9 "$ROOT_DIR/$ZIP_NAME" . -x ".git*" "README.md" "LICENSE"
)
echo "Built: $ROOT_DIR/$ZIP_NAME"
sha256sum "$ROOT_DIR/$ZIP_NAME"

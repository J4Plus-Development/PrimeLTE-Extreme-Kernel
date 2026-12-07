#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLCHAIN_PREFIX="${CROSS_COMPILE:-arm-linux-androideabi-}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/out}"
PKG_DIR="$ROOT_DIR/anykernel3"
ZIP_NAME="${ZIP_NAME:-J4Plus-Holistic-Kernel-v2.0-ULTIMATE-LOS19.1.zip}"

make -C "$ROOT_DIR" O="$OUT_DIR" ARCH=arm CROSS_COMPILE="$TOOLCHAIN_PREFIX" \
  HOSTCFLAGS="-fcommon -std=gnu11" LOCALVERSION= j4primelte_defconfig

make -C "$ROOT_DIR" O="$OUT_DIR" ARCH=arm CROSS_COMPILE="$TOOLCHAIN_PREFIX" \
  HOSTCFLAGS="-fcommon -std=gnu11" LOCALVERSION= -j"$(nproc)"

ZIMAGE="$OUT_DIR/arch/arm/boot/zImage"
ZIMAGE_DTB="$OUT_DIR/arch/arm/boot/zImage-dtb"
python3 - "$OUT_DIR/System.map" "$ZIMAGE" "$ZIMAGE_DTB" <<'PY'
import os, sys
smap = {}
with open(sys.argv[1]) as f:
    for line in f:
        p = line.split()
        if len(p) == 3 and p[2] in ("_text", "_end"):
            smap[p[2]] = int(p[0], 16)
dtb_off = os.path.getsize(sys.argv[2])
with open(sys.argv[3], "rb") as f:
    z = f.read()
assert z[dtb_off:dtb_off + 4] == b"\xd0\x0d\xfe\xed", f"Missing appended DTB at offset {dtb_off}"
phys_end = (smap["_end"] - smap["_text"]) + 0x80008000
end_with_dtb = phys_end + (len(z) - dtb_off)
headroom = 0x82000000 - end_with_dtb
print(f"Kernel RAM map: phys_end={hex(phys_end)}, end_with_dtb={hex(end_with_dtb)}, headroom={headroom} bytes")
assert headroom >= 0x80000, f"Insufficient headroom below ramdisk_addr 0x82000000: {headroom}"
PY

cp -f "$ZIMAGE_DTB" "$PKG_DIR/zImage-dtb"
(
  cd "$PKG_DIR"
  zip -r9 "$ROOT_DIR/$ZIP_NAME" . -x ".git*"
)
rm -f "$PKG_DIR/zImage-dtb"
echo "Built: $ROOT_DIR/$ZIP_NAME"
sha256sum "$ROOT_DIR/$ZIP_NAME"

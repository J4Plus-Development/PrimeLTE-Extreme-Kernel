### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# global properties
properties() { '
kernel.string=PrimeLTE Extreme Kernel by FhDBro & smartworldarafath
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=j4primelte
device.name2=SM-J415F
device.name3=j4primeltexx
device.name4=j4primeltedx
device.name5=j4primelteser
device.name6=SM-J415FN
device.name7=SM-J415G
device.name8=SM-J415GN
device.name9=SM-J415N
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties

### AnyKernel install
# boot shell variables
BLOCK=boot;
IS_SLOT_DEVICE=0;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh;

### Lossless Android v0 boot install (byte-exact zImage-dtb + untouched Magisk ramdisk)
write_le32() {
  local v b0 b1 b2 b3
  v=$1
  b0=$((v & 255))
  b1=$(((v >> 8) & 255))
  b2=$(((v >> 16) & 255))
  b3=$(((v >> 24) & 255))
  printf "\\$(printf '%03o' "$b0")\\$(printf '%03o' "$b1")\\$(printf '%03o' "$b2")\\$(printf '%03o' "$b3")" > "$2"
}

read_le32() {
  dd if="$1" bs=1 skip="$2" count=4 2>/dev/null | od -An -tu4 | tr -cd '0-9'
}

hex_to_bin() {
  local hex i ch out
  hex=$1
  out=$2
  : > "$out"
  i=1
  while [ "$i" -le "${#hex}" ]; do
    ch=$(printf '%s' "$hex" | cut -c"$i-$((i+1))")
    printf "\\$(printf '%03o' "0x$ch")" >> "$out"
    i=$((i + 2))
  done
}

lossless_boot_install() {
  local kfile ksz rsz ssz psz hver magic kpad rpad sha_hex orig_sz new_sz

  kfile="$AKHOME/zImage-dtb"
  [ -f "$kfile" ] || abort "Missing zImage-dtb in AnyKernel3 archive!"

  BLOCK=$(echo "$BLOCK" | cut -d' ' -f1)
  [ -e "$BLOCK" ] || abort "Invalid boot partition: $BLOCK"

  ui_print " " "Dumping boot partition ($BLOCK)..."
  dd if="$BLOCK" of="$BOOTIMG" bs=1048576 || abort "Dumping boot partition failed!"

  magic=$(dd if="$BOOTIMG" bs=8 count=1 2>/dev/null)
  [ "$magic" = "ANDROID!" ] || abort "Invalid Android boot magic!"

  ssz=$(read_le32 "$BOOTIMG" 24)
  psz=$(read_le32 "$BOOTIMG" 36)
  hver=$(read_le32 "$BOOTIMG" 40)
  [ "$psz" = "2048" ] || abort "Unsupported page size ($psz)!"
  [ "$hver" = "0" ] || abort "Unsupported boot header version ($hver)!"
  [ "$ssz" = "0" ] || abort "Unsupported second bootloader ($ssz)!"

  mkdir -p "$SPLITIMG"
  cd "$SPLITIMG" || abort "Cannot enter $SPLITIMG!"

  magiskboot unpack -n -h "$BOOTIMG" >&2 || abort "Extracting original ramdisk failed!"
  [ -f ramdisk.cpio ] || abort "Missing ramdisk.cpio after unpack!"

  ksz=$(wc -c < "$kfile" | tr -cd '0-9')
  rsz=$(wc -c < ramdisk.cpio | tr -cd '0-9')

  dd if="$BOOTIMG" of=hdr.bin bs=2048 count=1 2>/dev/null
  write_le32 "$ksz" ksz.bin
  write_le32 "$rsz" rsz.bin
  write_le32 0 ssz.bin

  dd if=ksz.bin of=hdr.bin bs=1 seek=8 count=4 conv=notrunc 2>/dev/null
  dd if=rsz.bin of=hdr.bin bs=1 seek=16 count=4 conv=notrunc 2>/dev/null

  sha_hex=$(cat "$kfile" ksz.bin ramdisk.cpio rsz.bin ssz.bin | sha1sum | cut -d' ' -f1)
  [ "${#sha_hex}" = "40" ] || abort "SHA-1 calculation failed!"
  hex_to_bin "$sha_hex" id20.bin
  dd if=id20.bin of=hdr.bin bs=1 seek=576 count=20 conv=notrunc 2>/dev/null
  dd if=/dev/zero of=hdr.bin bs=1 seek=596 count=12 conv=notrunc 2>/dev/null

  kpad=$(((2048 - (ksz % 2048)) % 2048))
  rpad=$(((2048 - (rsz % 2048)) % 2048))

  ui_print " " "Assembling lossless boot image (kernel=${ksz}B, ramdisk=${rsz}B)..."
  {
    cat hdr.bin
    cat "$kfile"
    [ "$kpad" -gt 0 ] && dd if=/dev/zero bs="$kpad" count=1 2>/dev/null
    cat ramdisk.cpio
    [ "$rpad" -gt 0 ] && dd if=/dev/zero bs="$rpad" count=1 2>/dev/null
  } > "$AKHOME/boot-new.img" || abort "Assembling boot-new.img failed!"

  orig_sz=$(wc -c < "$BOOTIMG" | tr -cd '0-9')
  new_sz=$(wc -c < "$AKHOME/boot-new.img" | tr -cd '0-9')
  [ "$new_sz" -le "$orig_sz" ] || abort "New boot image ($new_sz) exceeds partition ($orig_sz)!"

  ui_print " " "Flashing lossless boot image ($new_sz bytes)..."
  blockdev --setrw "$BLOCK" 2>/dev/null || true
  cat "$AKHOME/boot-new.img" /dev/zero > "$BLOCK" 2>/dev/null || true
  sync
}

lossless_boot_install
## end boot install

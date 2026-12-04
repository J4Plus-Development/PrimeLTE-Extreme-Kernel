### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# global properties
properties() { '
kernel.string=J4Plus Holistic Kernel (LineageOS 19.1)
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

# boot install (kernel-only, ramdisk untouched for Magisk 30.7)
split_boot;
flash_boot;
## end boot install

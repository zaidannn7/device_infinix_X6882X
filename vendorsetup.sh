#!/bin/bash

# Device dependencies
if [ ! -d vendor/infinix/X6882 ]; then
  git clone --single-branch -b los-23.2 https://github.com/zaidannn7/device_infinix_X6882X.git vendor/infinix/X6882
fi

if [ ! -d device/infinix/X6882-kernel ]; then
  git clone -b lineage-23.0 https://github.com/javas-prjkt/device_infinix_X6882-kernel.git device/infinix/X6882-kernel
fi

if [ ! -d device/mediatek/sepolicy_vndr ]; then
  git clone -b sixteen https://github.com/MillenniumOSS/android_device_mediatek_sepolicy_vndr.git device/mediatek/sepolicy_vndr
fi

if [ ! -d hardware/mediatek ]; then
  git clone -b sixteen https://github.com/X6882-build/android_hardware_mediatek2 hardware/mediatek
fi

if [ ! -d vendor/mediatek/ims ]; then
  git clone -b sixteen-oem https://github.com/MillenniumOSS/android_vendor_mediatek_ims.git vendor/mediatek/ims
fi

if [ ! -d hardware/millennium ]; then
  git clone -b sixteen https://github.com/MillenniumOSS/android_hardware_millennium.git hardware/millennium
fi

RET=0

# The platform policy already labels this proc node as proc_dirty.
sed -i '\|^genfscon[[:space:]]\+proc[[:space:]]\+/sys/vm/dirty_writeback_centisecs[[:space:]]\+u:object_r:proc_dirty:s0[[:space:]]*$|d' \
    device/mediatek/sepolicy_vndr/basic/non_plat/genfs_contexts || RET=$?

echo "- Applying Aperture Mediatek HFPS Mode"
cd packages/apps/Aperture
curl https://raw.githubusercontent.com/jvaswb/patches/refs/heads/sixteen/packages/apps/Aperture/0001-Aperture-Enable-MediaTek-HFPS-Mode-for-60-FPS-video-.patch | git am || {
  RET=$?
  git am --abort >/dev/null 2>&1
}
cd ../../../
echo "- Applying WPA3 Patch"
cd external/wpa_supplicant_8
curl https://raw.githubusercontent.com/jvaswb/patches/refs/heads/sixteen/external/wpa_supplicant_8/do_not_set_NL80211_WPA_VERSION_3.patch | git am || {
  RET=$?
  git am --abort >/dev/null 2>&1
}
cd ../../

if [ $RET -ne 0 ]; then
  echo "ERROR: Patch is not applied! Maybe it's already patched, or you'll have to adapt it to this specific rom source?"
else
  echo "OK: All patched"
fi

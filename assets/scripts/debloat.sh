#!/bin/bash


echo -en "\x1b[1;31mWARNING:\x1b[0m this permenently modifies /system and can only be undone via reflashing system.bin\ncontinue? [Y/n] "
read -rn1 continue
echo

if [[ "${continue,,}" != "y" ]]; then
  echo "Debloat Aborted"
  exit 1
fi

adb wait-for-device

echo "remounting partitions"
adb shell su -c "mount -o remount,rw /"
adb shell su -c "mount -o remount,rw /system"
adb shell su -c "mount -o remount,rw /vendor"
echo "Done!"

echo "installing com.android.launcher3 to priv-app"
adb push "$(dirname $0)/../apps/launcher3.apk" /sdcard/Launcher3.apk
adb shell su -c "mkdir /system/priv-app/Launcher3"
adb shell su -c "mv /sdcard/Launcher3.apk /system/priv-app/Launcher3/"
adb shell su -c "chmod 755 /system/priv-app/Launcher3"
adb shell su -c "chmod 644 /system/priv-app/Launcher3/Launcher3.apk"
adb shell su -c "chown -R 0:0 /system/priv-app/Launcher3"
echo "Done!"

echo "deleting /system/priv-app bloatware"
adb shell su -c "cd /system/priv-app; rm -rf rm_*" # rm_* -> rm_ is at the beggining of every randmcnally priv-app app
adb shell su -c "rm -r /vendor/app/rm_VehicleLink"    # deletes the extra bloatware app
echo "Done"

echo "Debloat Finished, remounting partitions"
adb shell su -c "mount -o remount,ro /"
adb shell su -c "mount -o remount,ro /system"
adb shell su -c "mount -o remount,ro /vendor"
echo "Finished! Rebooting"
sleep 0.25
adb reboot

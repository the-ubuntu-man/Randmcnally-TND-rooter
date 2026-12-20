#!/bin/bash
echo "Are you sure you want to root your device this is very hard to undo"
read -rsn1 -p "Press any key to coninue CTRL+C to cancel"
adb wait-for-device

echo -e "\nRebooting to bootloader if you TND doesn't enter BL mode turn it off and power it on while holding volume down, then select fastboot/bootloader"
adb reboot bootloader

echo "For this step you will need physical access to the TND, IF IT ASKS YOU TO PRESS VOLUME UP TO UNLOCK IT PRESS VOLUME DOWN (their roles are switched)"
fastboot oem unlock
fastboot oem unlock_critical
fastboot flashing unlock
fastboot flashing unlock_critical

echo "Downloading mtkclient exploit"
git clone https://github.com/bkerler/mtkclient

if ! test -d ./mtkclient/venv; then
  bash "$(dirname $0)/venv.sh"
fi

fastboot reboot

mkdir backup 2>/dev/null
#bash "$(dirname $0)/mtkexec.sh" rl ./backup --skip userdata,navidata # SKIP BACKUP
bash "$(dirname $0)/mtkexec.sh" reset

echo "Please unplug the usb cord and then turn the device on, once the device is on and unlocked continue (REMEBER TO RE-ENABLE ADB DEBUGGING)..."

adb wait-for-device

echo "Installing and launching magisk via ADB"
adb install assets/apps/magisk_22000.apk
adb install assets/apps/magisk_26400.apk 2>/dev/null
echo "Sending boot.img"
adb push backup/boot.bin /sdcard/boot.img
echo "Done, now open magisk and patch the boot.bin. when done type the code after magisk_patched..._<code>.img. boot.bin is not on the sdcard its on Internal Storage"
read -p "Code: " code
code=m8cI2

cd mtkclient
adb wait-for-device
adb pull "$(adb shell ls "/sdcard/Download/magisk*$code.img")"

echo "Rebooting to bootloader if you TND doesn't enter BL mode turn it off and power it on while holding volume down, then select fastboot/bootloader"
adb reboot bootloader

fastboot flash boot "magisk"*"$code.img"
fastboot reboot
cd ..

adb wait-for-device
echo "Patching Boot"
bash ./assets/scripts/boot-fix.sh


echo "Rooted!"

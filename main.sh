#!/bin/bash

cd "$(dirname $0)"
if [[ "$(id -u)" -ne 0 ]]; then
  echo "You are not root!"
  exit 1
fi

dependencies=("adb" "fastboot" "git" "python3")

echo "checking dependencies..."
for dep in "${dependencies[@]}"; do
  if ! command -v "$dep" &>/dev/null; then
    echo "[$(date +"%I:%M %P")] Error: [$dep] is not installed"
    exit 1
  fi
done
echo -e "Done!\n"

adb wait-for-device

if [ "$(adb shell getprop persist.root.rooted)" = "1" ]; then
  adb shell su -c "resetprop --delete persist.root.rooted" # Cleaning up my mess
fi

fix_nvram_boot_sha256="f0b4628e296696c682af08e3898b18973f148762761d533b096eba323cf3ce41"

recovery () {
    clear
    echo "Warning: Your boot fix (/data/adb/post-fs-data.d/fix_nvram_boot.sh) is outdated, corrupted or has been edited"
    echo "0: Exit"
    echo "1: Continue"
    echo "2: Continue & update checksum"

    read -rp "Recovery % " recoveryopt

    if [ "$recoveryopt" = "1" ]; then
      continue
    elif [ "$recoveryopt" = "2" ]; then
      sed -i "s/^fix_nvram_boot_sha256=.*/fix_nvram_boot_sha256=\"$(adb shell su -c 'sha256sum /data/adb/post-fs-data.d/fix_nvram_boot.sh 2>/dev/null | cut -d" " -f1')\"/" "$(readlink -f "$0")"
    else
      exit 1
    fi
}

while :; do
  adb wait-for-device
  echo "done."
  echo
  echo
  if adb shell 'command -v su >/dev/null 2>&1'; then
    rooted=1
  else
    rooted=0
  fi

  if [ "$rooted" -eq 1 ] && adb shell su -c 'test -f /data/adb/post-fs-data.d/fix_nvram_boot.sh'; then
    if [ ! "$(adb shell su -c 'sha256sum /data/adb/post-fs-data.d/fix_nvram_boot.sh 2>/dev/null' | cut -d" " -f1)" = "$fix_nvram_boot_sha256" ]; then
      recovery
    fi
  fi

  echo "---- TND ROOTER ----"
  echo "0: Quit"
  if [ $rooted -eq 1 ]; then
    echo -en "\x1b[1;32m"
    rootOption="\x1b[1;32m[ROOT]\x1b[0m"
  fi
  echo -e "1: Root System\x1b[0m"
  if [ $rooted -eq 1 ]; then
    echo -e "2: Debloat $rootOption"
  fi

  echo -e "\nRepair Options & Patch Options for Broken/Outdated Devices"
  if [ $rooted -eq 1 ] && ! adb shell su -c 'test -f /data/adb/post-fs-data.d/fix_nvram_boot.sh'; then
    echo -e "F1: Fix Boot $rootOption"
  fi
  echo "--------------------"
  echo ""
  read -rp "TND ROOTER % " opt

  case "$opt" in
    0)
      break
      ;;
    1)
      if [ "$rooted" -eq 1 ]; then
        echo "You are already rooted..."
      else
        bash ./assets/scripts/root.sh
      fi
      ;;
    2)
      if [ "$rooted" -eq 1 ]; then
        bash ./assets/scripts/debloat.sh
      fi
      ;;
    F1|f1)
      if [ "$rooted" -eq 1 ] && ! adb shell su -c 'test -f /data/adb/post-fs-data.d/fix_nvram_boot.sh'; then
        bash ./assets/scripts/boot-fix.sh
      fi
      ;;
    *)
      echo "Invalid option"
      ;;
  esac
done

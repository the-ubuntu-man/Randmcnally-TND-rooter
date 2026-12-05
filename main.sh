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
echo ""

while :; do 
  echo "waiting for adb device."
  adb wait-for-device
  echo "done."
  echo
  echo
  rooted="$(adb shell getprop persist.root.rooted)"
  echo "---- TND ROOTER ----"
  echo "0: Quit"
  if [[ "$rooted" = "1" ]]; then
    echo -en "\x1b[1;32m"
    rootOption="\x1b[1;32m[ROOT]\x1b[0m"
  else
    echo -en "\x1b[1;31m"
  fi
  echo -e "1: Root System\x1b[0m"
  if [[ "$rooted" = "1" ]]; then
    echo -e "2: Debloat $rootOption"
  fi
  echo "--------------------"
  echo ""
  read -rp "TND ROOTER % " opt

  if [ "$opt" -eq 0 ]; then
    break
  elif [ "$opt" -eq 1 ]; then
    if [[ "$rooted" = "1" ]]; then
      echo "You are already rooted..."
    else
      ./assets/scripts/root.sh
    fi
  elif [ "$opt" -eq 2 ] && [[ "$rooted" = "1" ]]; then
    ./assets/scripts/debloat.sh
  fi
done
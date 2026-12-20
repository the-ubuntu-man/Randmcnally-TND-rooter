#!/bin/bash

tmpfile="$(mktemp)"
trap 'rm -f "$tmpfile"' EXIT

cat > "$tmpfile" << 'EOF'
#!/system/bin/sh
magiskpolicy --live "allow nvram_daemon unlabeled file { read open getattr }"
resetprop service.nvram_init Ready
resetprop vendor.service.nvram_init Ready
EOF

adb push "$tmpfile" /data/local/tmp/fix_nvram_boot.sh
adb shell su -c 'cp /data/local/tmp/fix_nvram_boot.sh /data/adb/post-fs-data.d/fix_nvram_boot.sh'
adb shell su -c 'chmod 755 /data/adb/post-fs-data.d/fix_nvram_boot.sh'
adb shell su -c 'chown root:root /data/adb/post-fs-data.d/fix_nvram_boot.sh'
adb shell su -c 'rm /data/local/tmp/fix_nvram_boot.sh'

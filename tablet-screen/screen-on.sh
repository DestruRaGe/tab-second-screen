#!/bin/bash
# Pretend a tablet-shaped monitor is plugged into the empty DP-2 socket.
set -eu
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
here=$(dirname "$(readlink -f "$0")"); conn=DP-2
sys=$(ls -d /sys/class/drm/card*-$conn | head -1)
if [ "$(cat "$sys/status")" = connected ]; then
  cat "$sys/edid" | cmp -s - "$here/tab-s8-ultra.bin" && { echo "already on"; exit 0; }
  echo "a real monitor is using $conn; nothing changed"; exit 1
fi
mountpoint -q /sys/kernel/debug || mount -t debugfs none /sys/kernel/debug
cat "$here/tab-s8-ultra.bin" > "$(ls -d /sys/kernel/debug/dri/*/$conn | head -1)/edid_override"
echo on > "$sys/status"
card=$(dirname "$(readlink -f "$sys")")
echo "change $(cat /proc/sys/kernel/random/uuid) TABLETSCREEN=1" > "$card/uevent" || true
echo "status: $(cat "$sys/status")"

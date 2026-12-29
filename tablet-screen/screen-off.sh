#!/bin/bash
# Undo screen-on.sh. Never touches a real monitor on DP-2.
set -eu
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
here=$(dirname "$(readlink -f "$0")"); conn=DP-2
sys=$(ls -d /sys/class/drm/card*-$conn | head -1)
[ "$(cat "$sys/status")" = connected ] || { echo "already off"; exit 0; }
cat "$sys/edid" | cmp -s - "$here/tab-s8-ultra.bin" || { echo "a real monitor is using $conn; nothing changed"; exit 0; }
printf reset > "$(ls -d /sys/kernel/debug/dri/*/$conn | head -1)/edid_override"
echo detect > "$sys/status"
[ "$(cat "$sys/status")" = disconnected ] || echo off > "$sys/status"
card=$(dirname "$(readlink -f "$sys")")
echo "change $(cat /proc/sys/kernel/random/uuid) TABLETSCREEN=1" > "$card/uevent" || true
echo "status: $(cat "$sys/status")"

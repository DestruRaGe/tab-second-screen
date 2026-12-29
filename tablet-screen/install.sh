#!/bin/bash
# Install the automatic tablet screen. Remove with: sudo ./install.sh remove
set -eu
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"; D=/usr/local/libexec/tablet-screen
if [ "${1:-}" = remove ]; then
  systemctl stop tablet-screen.service || true
  rm -f /etc/polkit-1/rules.d/50-tablet-screen.rules /etc/udev/rules.d/90-tablet-screen.rules /etc/systemd/system/tablet-screen.service
  rm -f $D/screen-on.sh $D/screen-off.sh $D/tab-s8-ultra.bin; rmdir $D || true
  systemctl daemon-reload; udevadm control --reload; echo "Removed"; exit 0
fi
install -d $D
install -m 755 screen-on.sh screen-off.sh $D/
install -m 644 tab-s8-ultra.bin $D/
install -m 644 tablet-screen.service /etc/systemd/system/
u=${SUDO_USER:?Run with sudo from your normal account}
sed "s/@USER@/$u/" 50-tablet-screen.polkit.rules > /etc/polkit-1/rules.d/50-tablet-screen.rules
chmod 644 /etc/polkit-1/rules.d/50-tablet-screen.rules
install -m 644 90-tablet-screen.rules /etc/udev/rules.d/
# Optional, specific to your own monitors: keeps the login screen on the right one
if [ -f monitors-login.xml ]; then install -m 644 monitors-login.xml /etc/xdg/monitors.xml; restorecon /etc/xdg/monitors.xml; fi
restorecon -R $D /etc/polkit-1/rules.d/50-tablet-screen.rules /etc/systemd/system/tablet-screen.service /etc/udev/rules.d/90-tablet-screen.rules
systemctl daemon-reload; udevadm control --reload
udevadm trigger -c change /dev/uinput
systemctl start tablet-screen.service
echo "tablet screen: $(systemctl is-active tablet-screen.service || true)"
echo "Done"

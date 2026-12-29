#!/bin/bash
# Per-user part: connect Sunshine to the tablet screen. Run as your normal user, after sudo ./install.sh
set -eu
[ "$(id -u)" != 0 ] || { echo "Run without sudo"; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"
C=${XDG_CONFIG_HOME:-$HOME/.config}; U=app-dev.lizardbyte.app.Sunshine.service
mkdir -p "$C/sunshine" "$C/systemd/user/$U.d"
[ ! -f "$C/sunshine/sunshine.conf" ] || cp "$C/sunshine/sunshine.conf" "$C/sunshine/sunshine.conf.bak"
put(){ sed "s|@DIR@|$PWD|g" "user-config/$1" > "$2"; }
put sunshine.conf "$C/sunshine/sunshine.conf"
put tablet-disconnect-watch.service "$C/systemd/user/tablet-disconnect-watch.service"
put sunshine-dropin.conf "$C/systemd/user/$U.d/tablet-screen.conf"
[ -z "${NO_START:-}" ] || { echo "Files written, nothing started"; exit 0; }
systemctl --user daemon-reload
systemctl --user enable $U tablet-disconnect-watch.service
systemctl --user restart $U tablet-disconnect-watch.service
echo "Done. Open https://localhost:47990 to create a Sunshine login and pair Moonlight."

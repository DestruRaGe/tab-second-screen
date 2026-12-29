# Android tablet as a real extra monitor on GNOME Wayland (NVIDIA)

Open Moonlight on the tablet and tap **Desktop**: an extra monitor appears on the PC. Leave Moonlight: it is gone.
No dummy plug, no remote desktop session. Works over Wi-Fi.

Built for a Galaxy Tab S8 Ultra (2960x1848, 120 Hz) and tested on one PC: Fedora 45, GNOME 51, RTX 3080, driver 620.85.02.
Some NVIDIA driver versions are reported to ignore custom EDIDs, so other setups may behave differently.

## How it works
1. Moonlight starts a session; Sunshine runs `session-start.sh`.
2. `tablet-screen.service` loads a custom EDID into the unused **DP-2** connector through debugfs and forces it on.
3. GNOME sees a normal monitor; Sunshine captures it (KMS) and encodes it with NVENC (HEVC).
4. When Moonlight disconnects, `watch-disconnect.sh` restarts Sunshine, which switches the monitor off.

## Install
Needs [Sunshine](https://docs.lizardbyte.dev/projects/sunshine/latest/), `gdctl` (part of mutter), and Moonlight on the tablet.

    sudo ./tablet-screen/install.sh
    ./tablet-screen/setup-user.sh

`setup-user.sh` replaces `sunshine.conf` (the old one is kept as `sunshine.conf.bak`).
Then create a Sunshine login at https://localhost:47990, pair Moonlight, tap **Desktop**, and place the new monitor once in
Settings > Displays. Keep the folder where it is afterwards: Sunshine runs the scripts from it.

Moonlight settings used: Native Full Screen, 120 FPS, 80 Mbps, HEVC.

## Adapting it
- **Other tablet:** change the size, refresh rates and name in `make_edid.py`, then run `./make_edid.py tab-s8-ultra.bin`.
- **Other free connector:** replace `DP-2` in `screen-on.sh`, `screen-off.sh`, `wait-for-screen.sh` and `user-config/sunshine.conf`.
- **Login screen on the wrong monitor:** save a GNOME `monitors.xml` as `tablet-screen/monitors-login.xml` before installing.

## Security notes
- The polkit rule lets the installing user start and stop `tablet-screen.service` only, without a password.
- Sunshine is reachable from the local network; streaming needs a paired device, and its settings page is limited to the PC itself.

## Remove

    sudo ./tablet-screen/install.sh remove
    systemctl --user disable --now tablet-disconnect-watch.service
    rm ~/.config/systemd/user/app-dev.lizardbyte.app.Sunshine.service.d/tablet-screen.conf

Also remove `global_prep_cmd` and `output_name` from `~/.config/sunshine/sunshine.conf`.

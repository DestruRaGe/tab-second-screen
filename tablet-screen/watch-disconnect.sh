#!/bin/bash
# When the tablet leaves (closed, asleep, out of range), end the Sunshine session so the screen goes away
# and the next tap on Desktop starts fresh.
U=app-dev.lizardbyte.app.Sunshine.service
journalctl --user -u $U -f -n 0 -o cat | while read -r line; do
  case $line in *"CLIENT DISCONNECTED"*) ;; *) continue ;; esac
  sleep 3
  last=$(journalctl --user -u $U -n 400 -o cat | grep -oE 'CLIENT (DIS)?CONNECTED' | tail -1)
  [ "$last" = "CLIENT DISCONNECTED" ] || continue
  systemctl -q is-active tablet-screen.service && systemctl --user restart $U
done

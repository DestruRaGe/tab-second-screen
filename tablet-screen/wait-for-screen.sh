#!/bin/bash
# Run by Sunshine before streaming: wait until the tablet's own screen exists, so another screen is never streamed.
for _ in $(seq 40); do
  gdctl show 2>/dev/null | grep -q 'Monitor DP-2' && exit 0
  sleep 0.5
done
notify-send -a "Tablet screen" "The tablet screen isn't on" "Tap Desktop in Moonlight again." 2>/dev/null
exit 1

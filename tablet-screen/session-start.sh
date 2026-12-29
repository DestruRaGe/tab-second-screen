#!/bin/bash
# Sunshine runs this before each stream: switch the tablet screen on and wait for the desktop to use it.
cd "$(dirname "$(readlink -f "$0")")"
systemctl start tablet-screen.service && ./wait-for-screen.sh && sleep 1

#!/usr/bin/env bash

## Author: Abidán Brito
## This script toggles hypridle on/off (auto-lock, dim and DPMS on idle).

if pgrep -x hypridle >/dev/null; then
    pkill -x hypridle
    notify-send -u low "☕ Idle: auto-lock disabled" -t 3000
else
    setsid -f hypridle >/dev/null 2>&1
    notify-send -u low "🔒 Idle: auto-lock enabled" -t 3000
fi

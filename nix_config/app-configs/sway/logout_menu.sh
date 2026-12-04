#!/usr/bin/env bash

set -euo pipefail

if pkill -TERM -x swaynag 2>/dev/null; then
    exit 0
fi

exec swaynag \
    -t warning \
    -m ''\
    --background 1e1e2e \
    --border f38ba8 \
    --border-bottom f38ba8 \
    --button-background 313244 \
    --text cdd6f4 \
    --button-text cdd6f4 \
    -B 'Lock' 'swaylock' \
    -B 'Logout' 'swaymsg exit' \
    -B 'Reboot' 'systemctl reboot' \
    -B 'Power Off' 'systemctl poweroff'
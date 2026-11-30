#!/usr/bin/env bash

set -euo pipefail

choice=$(printf '%s\n' "Lock" "Logout" "Reboot" "Power Off" | wofi \
    --dmenu \
    --prompt "System" \
    --width 360 \
    --height 220 \
    --hide-search \
    --cache-file /dev/null)

case "${choice}" in
    Lock)
        hyprlock
        ;;
    Logout)
        command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'
        ;;
    Reboot)
        systemctl reboot
        ;;
    "Power Off")
        systemctl poweroff
        ;;
    *)
        ;;
esac
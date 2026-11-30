#!/usr/bin/env bash

set -euo pipefail

choice=$(printf '%s\n' "Lock" "Logout" "Reboot" "Power Off" | wofi \
    --dmenu \
    --prompt "System" \
    --width 300 \
    --height 150 \
    --hide-search \
    --define line_wrap=word \
    --cache-file /dev/null)

case "${choice}" in
    Lock)
        swaylock
        ;;
    Logout)
        mmsg dispatch quit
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
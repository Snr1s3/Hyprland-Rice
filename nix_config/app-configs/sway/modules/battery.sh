#!/usr/bin/env bash
set -euo pipefail

for supply in /sys/class/power_supply/*; do
    [[ -r "$supply/type" && "$(<"$supply/type")" == "Battery" ]] || continue
    [[ -r "$supply/capacity" ]] || continue

    level="$(<"$supply/capacity")"
    status="$(<"$supply/status" 2>/dev/null || true)"
    if [[ "$status" == "Charging" ]]; then
        printf 'BAT %s%% charging\n' "$level"
    else
        printf 'BAT %s%%\n' "$level"
    fi
    exit 0
done

printf 'BAT --\n'

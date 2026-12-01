#!/usr/bin/env bash
set -euo pipefail

volume_info="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)"
if [[ -z "$volume_info" ]]; then
    printf 'VOL --\n'
elif [[ "$volume_info" == *"[MUTED]"* ]]; then
    printf 'VOL muted\n'
else
    volume_percent="$(awk '{printf "%d", $2 * 100}' <<< "$volume_info")"
    printf 'VOL %s%%\n' "$volume_percent"
fi

#!/usr/bin/env bash
set -uo pipefail

module_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

printf '{"version":1,"click_events":false}\n'
printf '[\n'
printf '[]\n'

while :; do
    volume_text="$(bash "$module_dir/volume.sh" 2>/dev/null || printf 'VOL --')"
    layout_text="$(bash "$module_dir/keyboard-layout.sh" 2>/dev/null || printf '--')"
    clock_text="$(bash "$module_dir/clock.sh" 2>/dev/null || date '+%a %d %b  %H:%M')"

    status_items="$(jq -cn \
        --arg volume "$volume_text" \
        --arg layout "$layout_text" \
        --arg clock "$clock_text" \
        '[
            {full_text: $volume, color: "#cdd6f4"},
            {full_text: $layout, color: "#cba6f7"},
            {full_text: $clock, color: "#89b4fa"}
        ]')"
    printf ',%s\n' "$status_items"
    sleep 1
done

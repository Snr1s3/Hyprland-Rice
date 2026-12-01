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
    cpu_text="$(bash "$module_dir/cpu.sh" 2>/dev/null || printf 'CPU --')"
    ram_text="$(bash "$module_dir/ram.sh" 2>/dev/null || printf 'RAM --')"
    network_text="$(bash "$module_dir/network.sh" 2>/dev/null || printf 'NET --')"
    battery_text="$(bash "$module_dir/battery.sh" 2>/dev/null || true)"

    status_items="$(jq -cn \
        --arg volume "$volume_text" \
        --arg layout "$layout_text" \
        --arg clock "$clock_text" \
        --arg cpu "$cpu_text" \
        --arg ram "$ram_text" \
        --arg network "$network_text" \
        --arg battery "$battery_text" \
        '[
            {full_text: $volume, color: "#cdd6f4"},
            {full_text: $layout, color: "#cba6f7"},
            {full_text: $cpu, color: "#89dceb"},
            {full_text: $ram, color: "#a6e3a1"},
            {full_text: $network, color: "#89b4fa"}
        ] + (if $battery == "" then [] else [
            {full_text: $battery, color: "#f9e2af"}
        ] end) + [
            {full_text: $clock, color: "#89b4fa"}
        ]')"
    printf ',%s\n' "$status_items"
    sleep 1
done

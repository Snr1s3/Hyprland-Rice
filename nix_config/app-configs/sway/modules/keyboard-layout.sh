#!/usr/bin/env bash
set -euo pipefail

layout_name="$(swaymsg -t get_inputs -r 2>/dev/null | jq -r '[.[] | select(.type == "keyboard")][0] | .xkb_active_layout_name // .xkb_layout_names[.xkb_active_layout_index] // "Unknown"' 2>/dev/null || true)"
case "${layout_name,,}" in
    *catalan*) layout_text="CAT" ;;
    *spanish*) layout_text="ES" ;;
    *english*us*|*"us"*) layout_text="US" ;;
    *english*) layout_text="EN" ;;
    ""|unknown) layout_text="--" ;;
    *) layout_text="$layout_name" ;;
esac

printf '%s\n' "$layout_text"

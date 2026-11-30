#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"

geometry="$(slurp -b '#00000000' -c '#89b4faff' -s '#00000000')" || exit 0

timestamp="$(date +%Y%m%d-%H%M%S)"
screenshot="$DIR/$timestamp.png"

grim -g "$geometry" "$screenshot"
wl-copy --type image/png < "$screenshot"
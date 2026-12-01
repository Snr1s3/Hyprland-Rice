#!/usr/bin/env bash
set -euo pipefail

wired_ip=""
wifi_ip=""

while read -r _ iface _ cidr _; do
    iface="${iface%%@*}"
    ip="${cidr%%/*}"
    case "$iface" in
        en*|eth*) [[ -n "$wired_ip" ]] || wired_ip="$ip" ;;
        wl*|wlan*|wifi*) [[ -n "$wifi_ip" ]] || wifi_ip="$ip" ;;
    esac
done < <(ip -4 -o addr show up scope global 2>/dev/null || true)

if [[ -n "$wired_ip" && -n "$wifi_ip" ]]; then
    printf 'NET %s / %s\n' "$wired_ip" "$wifi_ip"
elif [[ -n "$wired_ip" ]]; then
    printf 'NET %s\n' "$wired_ip"
elif [[ -n "$wifi_ip" ]]; then
    printf 'NET %s\n' "$wifi_ip"
else
    printf 'NET disconnected\n'
fi

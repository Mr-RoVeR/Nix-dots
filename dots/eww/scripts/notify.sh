#!/usr/bin/env bash
set -uo pipefail

EWW_CFG="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

emit_status() {
    if ! command -v dunstctl >/dev/null 2>&1; then
        printf '{"count":0,"dnd":false,"icon":"󰂚"}\n'
        return
    fi

    local paused waiting icon
    paused="$(dunstctl is-paused 2>/dev/null || true)"
    [[ "$paused" == "true" ]] || paused="false"

    waiting="$(dunstctl count waiting 2>/dev/null || true)"
    [[ "$waiting" =~ ^[0-9]+$ ]] || waiting=0

    icon="󰂚"
    if [[ "$paused" == "true" ]]; then
        icon="󰂛"
    elif (( waiting > 0 )); then
        icon="󱅫"
    fi

    printf '{"count":%d,"dnd":%s,"icon":"%s"}\n' "$waiting" "$paused" "$icon"
}

case "${1:-status}" in
    status)
        emit_status
        ;;
    toggle-dnd)
        if command -v dunstctl >/dev/null 2>&1; then
            dunstctl set-paused toggle 2>/dev/null || true
            eww --config "$EWW_CFG" update "notif=$(emit_status)" >/dev/null 2>&1 || true
        fi
        ;;
    pop)
        if command -v dunstctl >/dev/null 2>&1; then
            dunstctl history-pop 2>/dev/null || true
            eww --config "$EWW_CFG" update "notif=$(emit_status)" >/dev/null 2>&1 || true
        fi
        ;;
    clear)
        if command -v dunstctl >/dev/null 2>&1; then
            dunstctl close-all 2>/dev/null || true
            eww --config "$EWW_CFG" update "notif=$(emit_status)" >/dev/null 2>&1 || true
        fi
        ;;
    *)
        printf 'Usage: %s {status|toggle-dnd|pop|clear}\n' "$0" >&2
        exit 2
        ;;
esac

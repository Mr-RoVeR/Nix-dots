#!/usr/bin/env bash
set -uo pipefail

EWW_CFG="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

emit_status() {
    if ! command -v dunstctl >/dev/null 2>&1; then
        echo '{"count":0,"dnd":false,"icon":"󰂚"}'
        return
    fi

    local paused waiting icon
    paused="$(dunstctl is-paused 2>/dev/null || echo false)"
    waiting="$(dunstctl count waiting 2>/dev/null || echo 0)"
    [[ "$waiting" =~ ^[0-9]+$ ]] || waiting=0

    icon="󰂚"
    if [ "$paused" = "true" ]; then
        icon="󰂛"
    elif [ "$waiting" -gt 0 ]; then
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
            dunstctl set-paused toggle
            eww --config "$EWW_CFG" update notif="$(emit_status)"
        fi
        ;;
    pop)
        if command -v dunstctl >/dev/null 2>&1; then
            dunstctl history-pop
            eww --config "$EWW_CFG" update notif="$(emit_status)"
        fi
        ;;
    clear)
        if command -v dunstctl >/dev/null 2>&1; then
            dunstctl close-all
            eww --config "$EWW_CFG" update notif="$(emit_status)"
        fi
        ;;
esac

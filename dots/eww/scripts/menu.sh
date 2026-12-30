#!/usr/bin/env bash
set -uo pipefail

EWW_CFG="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
MENUS=("calendar_menu" "control_center" "power_menu")

close_all() {
    local menu
    for menu in "${MENUS[@]}"; do
        eww --config "$EWW_CFG" close "$menu" 2>/dev/null || true
    done
}

case "${1:-}" in
    close)
        close_all
        ;;
    toggle)
        target="${2:-}"
        [[ -n "$target" ]] || exit 1
        if eww --config "$EWW_CFG" active-windows 2>/dev/null | grep -Eq "(^|: )${target}$"; then
            eww --config "$EWW_CFG" close "$target"
        else
            close_all
            eww --config "$EWW_CFG" open "$target"
        fi
        ;;
    *)
        printf 'Usage: %s {close|toggle <window>}\n' "$0" >&2
        exit 2
        ;;
esac

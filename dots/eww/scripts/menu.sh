#!/usr/bin/env bash
set -uo pipefail

MENUS=("calendar_menu" "control_center" "power_menu")

close_all() {
    for m in "${MENUS[@]}"; do
        eww close "$m" 2>/dev/null || true
    done
}

case "${1:-}" in
    close)
        close_all
        ;;
    toggle)
        target="${2:-}"
        [ -z "$target" ] && exit 1
        if eww active-windows | grep -q "$target"; then
            eww close "$target"
        else
            close_all
            eww open "$target"
        fi
        ;;
esac

#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
WAYBAR_DIR="$(cd -- "$DIR/../waybar" && pwd)"

stop_waybar() {
    pkill -x .waybar-wrapped 2>/dev/null || true
    pkill -x waybar 2>/dev/null || true
}

stop_eww() {
    eww --config "$DIR" kill 2>/dev/null || true
}

start_eww() {
    command -v eww >/dev/null 2>&1 || {
        printf 'eww is not installed or not in PATH\n' >&2
        exit 127
    }

    stop_waybar
    stop_eww
    eww --config "$DIR" daemon

    for _ in $(seq 1 30); do
        if eww --config "$DIR" active-windows >/dev/null 2>&1; then
            eww --config "$DIR" open bar
            return 0
        fi
        sleep 0.1
    done

    printf 'Eww daemon did not become ready; inspect `eww --config "%s" logs`\n' "$DIR" >&2
    stop_eww
    return 1
}

start_waybar() {
    command -v waybar >/dev/null 2>&1 || {
        printf 'waybar is not installed or not in PATH\n' >&2
        exit 127
    }

    stop_eww
    stop_waybar
    exec waybar --config "$WAYBAR_DIR/config" --style "$WAYBAR_DIR/style.css"
}

case "${1:-eww}" in
    eww)
        start_eww
        ;;
    waybar)
        start_waybar
        ;;
    -h|--help|help)
        printf 'Usage: %s [eww|waybar]\n' "$0"
        printf '  eww     Start the Eww bar (default).\n'
        printf '  waybar  Start the Waybar configuration in ../waybar.\n'
        ;;
    *)
        printf 'Unknown bar: %s\nUsage: %s [eww|waybar]\n' "$1" "$0" >&2
        exit 2
        ;;
esac

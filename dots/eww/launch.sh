#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

stop_waybar() {
    pkill -x .waybar-wrapped 2>/dev/null || true
    pkill -x waybar 2>/dev/null || true
}

stop_eww() {
    eww --config "$DIR" kill 2>/dev/null || true
    for _ in $(seq 1 15); do
        if ! eww --config "$DIR" ping >/dev/null 2>&1; then
            break
        fi
        sleep 0.1
    done
}

start_eww() {
    command -v eww >/dev/null 2>&1 || {
        printf 'eww is not installed or not in PATH\n' >&2
        exit 127
    }

    stop_waybar
    stop_eww
    eww --config "$DIR" daemon

    for _ in $(seq 1 40); do
        if eww --config "$DIR" ping >/dev/null 2>&1 || eww --config "$DIR" active-windows >/dev/null 2>&1; then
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

    local waybar_dir=""
    if [[ -d "$DIR/../waybar" ]]; then
        waybar_dir="$(cd -- "$DIR/../waybar" && pwd)"
    elif [[ -d "$HOME/.config/waybar" ]]; then
        waybar_dir="$HOME/.config/waybar"
    else
        printf 'Waybar config directory not found (checked %s/../waybar and %s/.config/waybar)\n' "$DIR" "$HOME" >&2
        exit 1
    fi

    stop_eww
    stop_waybar
    exec waybar --config "$waybar_dir/config" --style "$waybar_dir/style.css"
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

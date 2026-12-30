#!/usr/bin/env bash
set -uo pipefail

EWW_CFG="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
UNIT="eww-caffeine.service"
PID_FILE="${XDG_RUNTIME_DIR:-/tmp}/eww-caffeine.pid"

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send -r 99120 -t 1800 "$1" "$2" || true
}

use_systemd_user() {
    command -v systemd-run >/dev/null 2>&1 &&
        command -v systemctl >/dev/null 2>&1 &&
        systemctl --user show-environment >/dev/null 2>&1
}

is_active() {
    if use_systemd_user && systemctl --user is-active --quiet "$UNIT" 2>/dev/null; then
        return 0
    fi
    if [[ -r "$PID_FILE" ]]; then
        local pid
        pid="$(<"$PID_FILE")"
        if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
            return 0
        fi
        rm -f "$PID_FILE"
    fi
    return 1
}

emit_status() {
    if is_active; then
        printf '{"active":true,"icon":"󰅶","label":"Awake"}\n'
    else
        printf '{"active":false,"icon":"󰾪","label":"Sleep On"}\n'
    fi
}

sync_eww() {
    if command -v eww >/dev/null 2>&1 && eww --config "$EWW_CFG" ping >/dev/null 2>&1; then
        eww --config "$EWW_CFG" update "caffeine=$(emit_status)" >/dev/null 2>&1 || true
    fi
}

start_caffeine() {
    if is_active; then
        return 0
    fi
    if ! command -v systemd-inhibit >/dev/null 2>&1; then
        notify "Caffeine" "systemd-inhibit is not available"
        return 1
    fi

    if use_systemd_user; then
        systemctl --user reset-failed "$UNIT" >/dev/null 2>&1 || true
        systemd-run --user --unit="$UNIT" --collect \
            --description="Caffeine Idle Inhibitor" \
            systemd-inhibit --what=idle --who="Caffeine" \
            --why="Keep system awake (bar toggle)" --mode=block \
            sleep infinity >/dev/null 2>&1
    else
        nohup systemd-inhibit --what=idle --who="Caffeine" \
            --why="Keep system awake (bar toggle)" --mode=block \
            sleep infinity </dev/null >/dev/null 2>&1 &
        printf '%s\n' "$!" > "$PID_FILE"
    fi
    notify "Caffeine Enabled" "System will stay awake"
}

stop_caffeine() {
    if use_systemd_user; then
        systemctl --user stop "$UNIT" >/dev/null 2>&1 || true
        systemctl --user reset-failed "$UNIT" >/dev/null 2>&1 || true
    fi
    if [[ -r "$PID_FILE" ]]; then
        local pid
        pid="$(<"$PID_FILE")"
        if [[ "$pid" =~ ^[0-9]+$ ]]; then
            kill "$pid" 2>/dev/null || true
        fi
        rm -f "$PID_FILE"
    fi
    notify "Caffeine Disabled" "Normal idle and sleep restored"
}

case "${1:-status}" in
    status)
        emit_status
        ;;
    on)
        start_caffeine
        sync_eww
        ;;
    off)
        stop_caffeine
        sync_eww
        ;;
    toggle)
        if is_active; then
            stop_caffeine
        else
            start_caffeine
        fi
        sync_eww
        ;;
    *)
        printf 'Usage: %s {status|toggle|on|off}\n' "$0" >&2
        exit 2
        ;;
esac

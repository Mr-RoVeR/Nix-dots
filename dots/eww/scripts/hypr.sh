#!/usr/bin/env bash
set -uo pipefail

is_lua_hyprland() {
    command -v hyprctl >/dev/null 2>&1 || return 1
    hyprctl systeminfo 2>/dev/null | grep -qiE 'configProvider:[[:space:]]*lua'
}

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send "$1" "$2" || true
}

spawn_detached() {
    nohup "$@" </dev/null >/dev/null 2>&1 &
}

find_terminal() {
    local term
    for term in kitty ghostty foot alacritty; do
        if command -v "$term" >/dev/null 2>&1; then
            printf '%s' "$term"
            return 0
        fi
    done
    return 1
}

case "${1:-}" in
    focus-workspace)
        ws="${2:-}"
        [[ "$ws" =~ ^[0-9]+$ ]] || exit 1
        if is_lua_hyprland; then
            hyprctl dispatch "hl.dsp.focus({ workspace = \"$ws\" })" >/dev/null 2>&1
        else
            hyprctl dispatch workspace "$ws" >/dev/null 2>&1
        fi
        ;;

    exit)
        if command -v uwsm >/dev/null 2>&1 && uwsm check is-active >/dev/null 2>&1; then
            uwsm stop
        elif is_lua_hyprland; then
            hyprctl dispatch 'hl.dsp.exit()' >/dev/null 2>&1
        else
            hyprctl dispatch exit >/dev/null 2>&1
        fi
        ;;

    launcher)
        mode="${2:-drun}"
        if [[ -x "$HOME/nixos-config/dots/rofi/launcher.sh" ]]; then
            spawn_detached "$HOME/nixos-config/dots/rofi/launcher.sh" "$mode"
        elif [[ -x "$HOME/.config/rofi/launcher.sh" ]]; then
            spawn_detached "$HOME/.config/rofi/launcher.sh" "$mode"
        elif command -v rofi >/dev/null 2>&1; then
            spawn_detached rofi -show "$mode"
        else
            notify "Launcher" "rofi is not installed"
            exit 1
        fi
        ;;

    terminal-btop)
        term="$(find_terminal || true)"
        if [[ -z "$term" ]]; then
            notify "Terminal" "No supported terminal found (kitty, ghostty, foot, alacritty)"
            exit 1
        fi
        if [[ "$term" == "kitty" ]]; then
            spawn_detached kitty --class kitty-btop -e btop
        else
            spawn_detached "$term" -e btop
        fi
        ;;

    terminal-nmtui)
        term="$(find_terminal || true)"
        if [[ -z "$term" ]]; then
            notify "Terminal" "No supported terminal found (kitty, ghostty, foot, alacritty)"
            exit 1
        fi
        spawn_detached "$term" -e nmtui
        ;;

    spawn)
        shift
        [[ $# -gt 0 ]] || exit 1
        if command -v "$1" >/dev/null 2>&1; then
            spawn_detached "$@"
        else
            notify "Launcher" "$1 is not installed"
            exit 1
        fi
        ;;

    *)
        printf 'Usage: %s {focus-workspace <id>|exit|launcher [drun|run]|terminal-btop|terminal-nmtui|spawn <cmd...>}\n' "$0" >&2
        exit 2
        ;;
esac

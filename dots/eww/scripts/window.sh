#!/usr/bin/env bash
set -uo pipefail

emit() {
    local app
    app="$(hyprctl activewindow -j 2>/dev/null | jq -r '(.class | select(. != null and . != "")) // .initialClass // ""' 2>/dev/null || true)"
    [[ "$app" == "null" ]] && app=""
    printf '%s\n' "$app"
}

emit

if [[ -n "${XDG_RUNTIME_DIR:-}" && -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    socket="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
else
    socket=""
fi

if [[ -n "$socket" ]] && command -v socat >/dev/null 2>&1; then
    while true; do
        if [[ -S "$socket" ]]; then
            socat -U - "UNIX-CONNECT:$socket" 2>/dev/null |
                while IFS= read -r event; do
                    case "$event" in
                        activewindow\>*|activewindowv2\>*|closewindow\>*|focusedmon\>*|focusedmonv2\>*|windowtitle\>*|windowtitlev2\>*)
                            emit
                            ;;
                    esac
                done
        fi
        sleep 2
        emit
    done
else
    while sleep 2; do
        emit
    done
fi

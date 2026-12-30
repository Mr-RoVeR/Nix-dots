#!/usr/bin/env bash
set -uo pipefail

last_app="__UNSET__"

resolve_socket() {
    local runtime_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" && -S "$runtime_dir/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" ]]; then
        printf '%s' "$runtime_dir/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
        return 0
    fi
    local candidate=""
    candidate="$(ls -1t "$runtime_dir"/hypr/*/.socket2.sock 2>/dev/null | head -n1 || true)"
    [[ -S "$candidate" ]] && printf '%s' "$candidate"
}

emit() {
    local app
    app="$(hyprctl activewindow -j 2>/dev/null | jq -r '(.class | select(. != null and . != "")) // .initialClass // ""' 2>/dev/null || true)"
    [[ "$app" == "null" ]] && app=""
    if [[ "$app" != "$last_app" ]]; then
        last_app="$app"
        printf '%s\n' "$app"
    fi
}

emit

while true; do
    socket="$(resolve_socket)"
    if [[ -n "$socket" && -S "$socket" ]] && command -v socat >/dev/null 2>&1; then
        socat -U - "UNIX-CONNECT:$socket" 2>/dev/null |
            while IFS= read -r event; do
                case "$event" in
                    activewindow\>*|activewindowv2\>*|closewindow\>*|focusedmon\>*|focusedmonv2\>*)
                        emit
                        ;;
                esac
            done
        sleep 1
        emit
    else
        sleep 2
        emit
    fi
done

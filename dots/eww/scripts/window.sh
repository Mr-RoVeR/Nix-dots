#!/usr/bin/env bash
set -uo pipefail

emit() {
    local title
    title="$(hyprctl activewindow -j 2>/dev/null | jq -r '.title // ""')"
    if [ -z "$title" ] || [ "$title" = "null" ]; then
        echo ""
    else
        echo "$title"
    fi
}

emit

SOCK="${XDG_RUNTIME_DIR}/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock"
if [ -S "$SOCK" ] && command -v socat >/dev/null 2>&1; then
    socat -U - "UNIX-CONNECT:${SOCK}" | while read -r line; do
        case "$line" in
            activewindow*|closewindow*)
                emit
                ;;
        esac
    done
fi

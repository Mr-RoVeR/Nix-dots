#!/usr/bin/env bash
set -uo pipefail

emit() {
    local active occupied
    active="$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.id // 1')"
    occupied="$(hyprctl workspaces -j 2>/dev/null | jq -c '[.[] | select(.windows > 0) | .id]')"
    jq -nc --argjson act "${active:-1}" --argjson occ "${occupied:-[]}" '
        [range(1; 6) | . as $i | {
            id: $i,
            active: ($i == $act),
            occupied: ($occ | index($i) != null)
        }]
    '
}

emit

SOCK="${XDG_RUNTIME_DIR}/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock"
if [ -S "$SOCK" ] && command -v socat >/dev/null 2>&1; then
    socat -U - "UNIX-CONNECT:${SOCK}" | while read -r line; do
        case "$line" in
            workspace*|createworkspace*|destroyworkspace*|focusedmon*|openwindow*|closewindow*|movewindow*)
                emit
                ;;
        esac
    done
fi

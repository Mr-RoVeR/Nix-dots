#!/usr/bin/env bash
set -uo pipefail

# Keep the workspace state in one JSON value so Eww only redraws when it changes.
get_active() {
    local active
    active="$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.id // 1' 2>/dev/null || true)"
    [[ "$active" =~ ^-?[0-9]+$ ]] || active=1
    printf '%s' "$active"
}

get_occupied() {
    local occupied
    occupied="$(hyprctl workspaces -j 2>/dev/null | jq -c '[.[] | select(.id > 0 and .windows > 0) | .id]' 2>/dev/null || true)"
    jq -e 'type == "array"' <<<"$occupied" >/dev/null 2>&1 || occupied='[]'
    printf '%s' "$occupied"
}

render() {
    jq -nc --argjson active "$active" --argjson occupied "$occupied" '
        (([range(1; 10)] + $occupied + (if $active > 0 then [$active] else [] end)) | unique | sort)
        | map(. as $id | {
            id: $id,
            active: ($id == $active),
            occupied: ($occupied | index($id) != null)
        })
    '
}

refresh_all() {
    active="$(get_active)"
    occupied="$(get_occupied)"
    render
}

# Fallback when the Hyprland event socket or socat is unavailable. Poll the
# active workspace frequently, but refresh the more expensive occupancy list
# only once per second.
poll_once() {
    local next_active next_occupied changed=0

    next_active="$(get_active)"
    if [[ "$next_active" != "$active" ]]; then
        active="$next_active"
        changed=1
    fi

    if (( SECONDS >= next_occupancy_refresh )); then
        next_occupied="$(get_occupied)"
        if [[ "$next_occupied" != "$occupied" ]]; then
            occupied="$next_occupied"
            changed=1
        fi
        next_occupancy_refresh=$((SECONDS + 1))
    fi

    (( changed )) && render
}

active="$(get_active)"
occupied="$(get_occupied)"
next_occupancy_refresh=$((SECONDS + 1))
render

runtime_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
socket=""
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    socket="$runtime_dir/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
fi

while true; do
    if [[ -n "$socket" && -S "$socket" ]] && command -v socat >/dev/null 2>&1; then
        # Hyprland sends newline-delimited events. Read socket -> stdout and
        # refresh only for events that can affect workspace state.
        socat -u "UNIX-CONNECT:$socket" - 2>/dev/null |
            while IFS= read -r event; do
                case "$event" in
                    workspace\>*|workspacev2\>*|focusedmon\>*|focusedmonv2\>*|\
                    createworkspace\>*|createworkspacev2\>*|destroyworkspace\>*|\
                    destroyworkspacev2\>*|moveworkspace\>*|moveworkspacev2\>*|\
                    renameworkspace\>*|openwindow\>*|closewindow\>*|movewindow\>*|movewindowv2\>*)
                        refresh_all
                        ;;
                esac
            done

        # A compositor restart or socket disconnect returns here. Re-snapshot
        # before reconnecting so the first rendered state cannot be stale.
        active="$(get_active)"
        occupied="$(get_occupied)"
        render
        next_occupancy_refresh=$((SECONDS + 1))
        sleep 0.2
    else
        sleep 0.2
        poll_once
    fi
done

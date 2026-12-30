#!/usr/bin/env bash
set -uo pipefail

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
    local next_active next_occupied
    next_active="$(get_active)"
    next_occupied="$(get_occupied)"
    if [[ "$next_active" != "$active" || "$next_occupied" != "$occupied" ]]; then
        active="$next_active"
        occupied="$next_occupied"
        render
    fi
}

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

while true; do
    socket="$(resolve_socket)"
    if [[ -n "$socket" && -S "$socket" ]] && command -v socat >/dev/null 2>&1; then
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

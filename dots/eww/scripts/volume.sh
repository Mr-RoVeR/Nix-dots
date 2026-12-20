#!/usr/bin/env bash
set -uo pipefail

emit() {
    local output volume muted icon
    output="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || printf 'Volume: 0.50')"
    volume="$(awk '{ value=$2*100; if (value < 0) value=0; if (value > 100) value=100; printf "%d", value+0.5 }' <<< "$output")"
    [[ "$volume" =~ ^[0-9]+$ ]] || volume=50

    if grep -q 'MUTED' <<< "$output"; then
        muted="true"
        icon="󰝟"
    else
        muted="false"
        if (( volume == 0 )); then
            icon="󰝟"
        elif (( volume < 35 )); then
            icon=""
        elif (( volume < 70 )); then
            icon="󰖀"
        else
            icon=""
        fi
    fi

    printf '{"percent":%d,"muted":%s,"icon":"%s"}\n' "$volume" "$muted" "$icon"
}

case "${1:-watch}" in
    once)
        emit
        ;;
    watch)
        emit
        if command -v pactl >/dev/null 2>&1 && pactl info >/dev/null 2>&1; then
            while true; do
                pactl subscribe 2>/dev/null |
                    while IFS= read -r event; do
                        case "$event" in
                            *"Event 'change' on sink "*|*"Event 'change' on server"*) emit ;;
                        esac
                    done
                # Reconnect after PulseAudio/PipeWire restarts and refresh the
                # value even if the subscription ended without an event.
                sleep 1
                emit
            done
        else
            # Keep the listener useful when pactl exists but its server does not.
            while sleep 2; do
                emit
            done
        fi
        ;;
    *)
        printf 'Usage: %s [once|watch]\n' "$0" >&2
        exit 2
        ;;
esac

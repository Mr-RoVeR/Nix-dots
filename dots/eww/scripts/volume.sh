#!/usr/bin/env bash
set -uo pipefail

emit() {
    local out vol muted icon
    out="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || echo 'Volume: 0.50')"
    vol="$(awk '{printf "%d", $2 * 100 + 0.5}' <<< "$out")"
    if grep -q "MUTED" <<< "$out"; then
        muted="true"
        icon="󰝟"
    else
        muted="false"
        if [ "$vol" -eq 0 ]; then icon="󰝟"
        elif [ "$vol" -lt 35 ]; then icon=""
        elif [ "$vol" -lt 70 ]; then icon="󰖀"
        else icon=""
        fi
    fi
    printf '{"percent":%d,"muted":%s,"icon":"%s"}\n' "$vol" "$muted" "$icon"
}

emit

if command -v pactl >/dev/null 2>&1; then
    pactl subscribe 2>/dev/null | grep --line-buffered -E "Event 'change' on (sink|server)" | while read -r _; do
        emit
    done
else
    while sleep 2; do emit; done
fi

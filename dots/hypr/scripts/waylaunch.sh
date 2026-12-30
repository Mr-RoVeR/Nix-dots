#!/usr/bin/env fish

if not type -q waybar
    echo "waybar is not installed" >&2
    exit 127
end

pkill -x .waybar-wrapped >/dev/null 2>&1; or true
pkill -x waybar >/dev/null 2>&1; or true
sleep 0.4

waybar </dev/null >/dev/null 2>&1 &
disown

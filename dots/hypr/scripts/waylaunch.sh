#!/run/current-system/sw/bin/env fish

pkill -x .waybar-wrapped 2>/dev/null
pkill -x waybar 2>/dev/null
sleep 0.5

waybar >/dev/null 2>&1 &
disown

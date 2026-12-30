#!/usr/bin/env fish

for tool in cliphist rofi wl-copy
    if not type -q "$tool"
        if type -q notify-send
            notify-send "Clipboard" "$tool is not installed"
        end
        exit 1
    end
end

if pgrep -x rofi >/dev/null 2>&1; or pgrep -x .rofi-wrapped >/dev/null 2>&1
    pkill -x rofi >/dev/null 2>&1; or true
    pkill -x .rofi-wrapped >/dev/null 2>&1; or true
    exit 0
end

set -l theme_args
if test -f "$HOME/.config/rofi/style.rasi"
    set theme_args -theme "$HOME/.config/rofi/style.rasi"
else if test -f "$HOME/nixos-config/dots/rofi/style.rasi"
    set theme_args -theme "$HOME/nixos-config/dots/rofi/style.rasi"
end

set -l list (cliphist list 2>/dev/null)
if test (count $list) -eq 0
    if type -q notify-send
        notify-send -t 2000 "Clipboard" "History is empty."
    end
    exit 0
end

set -l selection (printf '%s\n' $list | rofi -dmenu -p "Clipboard" $theme_args)
or exit 0

if test -n "$selection"
    printf '%s\n' "$selection" | cliphist decode | wl-copy
end

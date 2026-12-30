#!/usr/bin/env fish

set -l assets "$HOME/.config/dunst/assets"
set -l eww_cfg "$HOME/.config/eww"

set -l action ""
if test (count $argv) -ge 1
    set action "$argv[1]"
end

switch "$action"
    case up
        brightnessctl -c backlight -e4 -n2 set 5%+ >/dev/null
        or exit 1
    case down
        brightnessctl -c backlight -e4 -n2 set 5%- >/dev/null
        or exit 1
    case '*'
        echo "Usage: "(status filename)" {up|down}" >&2
        exit 2
end

set -l pct (brightnessctl -m -c backlight 2>/dev/null | awk -F, 'NR==1{gsub(/%/,"",$4); print $4}')
if not string match -qr '^[0-9]+$' -- "$pct"
    set pct 50
end

set -l icon "$assets/brightness.svg"
if type -q dunstify
    if test -f "$icon"
        dunstify -r 99103 -t 1400 -u low -i "$icon" -h "int:value:$pct" "Brightness: $pct%"
    else
        dunstify -r 99103 -t 1400 -u low -h "int:value:$pct" "Brightness: $pct%"
    end
end

if type -q eww; and eww --config "$eww_cfg" ping >/dev/null 2>&1
    eww --config "$eww_cfg" update "brightness=$pct" >/dev/null 2>&1; or true
end

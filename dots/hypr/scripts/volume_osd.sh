#!/usr/bin/env fish

set -l assets "$HOME/.config/dunst/assets"
set -l eww_cfg "$HOME/.config/eww"

set -l action ""
if test (count $argv) -ge 1
    set action "$argv[1]"
end

switch "$action"
    case up
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
        or exit 1
    case down
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
        or exit 1
    case mute
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        or exit 1
    case mic-mute
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        or exit 1
    case '*'
        echo "Usage: "(status filename)" {up|down|mute|mic-mute}" >&2
        exit 2
end

if test "$action" = "mic-mute"
    set -l mic_out (wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null; or true)
    set -l msg "Microphone active"
    if string match -q '*MUTED*' -- "$mic_out"
        set msg "Microphone muted"
    end
    if type -q dunstify
        dunstify -r 99102 -t 1400 -u low "Microphone" "$msg"; or true
    end
    if type -q eww; and eww --config "$eww_cfg" ping >/dev/null 2>&1
        set -l mic_state ("$eww_cfg/scripts/sysinfo.sh" mic)
        eww --config "$eww_cfg" update "mic_muted=$mic_state" >/dev/null 2>&1; or true
    end
    exit 0
end

set -l out (wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
if test -z "$out"
    set out "Volume: 0.00"
end
set -l pct (printf '%s\n' "$out" | awk '{ v=$2*100; if (v<0) v=0; if (v>100) v=100; printf "%d", v+0.5 }')

set -l icon "$assets/volume.svg"
set -l summary "Volume: $pct%"
set -l hint_args -h "int:value:$pct"
if string match -q '*MUTED*' -- "$out"
    set icon "$assets/volume-mute.svg"
    set summary "Volume Muted"
    set hint_args -h "int:value:0"
end

if type -q dunstify
    if test -f "$icon"
        dunstify -r 99101 -t 1400 -u low -i "$icon" $hint_args "$summary"
    else
        dunstify -r 99101 -t 1400 -u low $hint_args "$summary"
    end
end

if type -q eww; and eww --config "$eww_cfg" ping >/dev/null 2>&1
    set -l vol_payload ("$eww_cfg/scripts/volume.sh" once)
    eww --config "$eww_cfg" update "volume=$vol_payload" >/dev/null 2>&1; or true
end

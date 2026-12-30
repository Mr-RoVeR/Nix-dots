#!/usr/bin/env fish

set -l mode "area"
if test (count $argv) -ge 1; and test -n "$argv[1]"
    set mode "$argv[1]"
end

for tool in grim wl-copy
    if not type -q "$tool"
        if type -q notify-send
            notify-send "Screenshot" "$tool is not installed"
        end
        exit 1
    end
end

set -l dir "$HOME/Pictures/Screenshots"
mkdir -p "$dir"
set -l file "$dir/Screenshot-"(date +%F_%H-%M-%S)".png"

function notify_shot --inherit-variable file
    if type -q dunstify
        dunstify -t 1500 -i "$file" $argv
    else if type -q notify-send
        notify-send -t 1500 -i "$file" $argv
    end
end

switch "$mode"
    case area
        if not type -q slurp
            notify_shot "Screenshot" "slurp is not installed"
            exit 1
        end
        set -l area (slurp 2>/dev/null)
        or exit 0
        if test -z "$area"
            exit 0
        end
        if type -q satty
            grim -g "$area" - | satty --filename - --copy-command wl-copy --output-filename "$file"
        else
            grim -g "$area" "$file"
            or exit 1
            wl-copy < "$file"
            notify_shot "Screenshot" "Region saved and copied to clipboard"
        end
    case full
        grim "$file"
        or exit 1
        wl-copy < "$file"
        notify_shot "Screenshot" "Fullscreen saved and copied to clipboard"
    case '*'
        echo "Usage: "(status filename)" [area|full]" >&2
        exit 2
end

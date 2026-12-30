#!/usr/bin/env fish

set -l wallpaper_dir "$HOME/.config/hypr/walls"
set -l fallback_dir "$HOME/nixos-config/dots/hypr/walls"

if not test -d "$wallpaper_dir"; and test -d "$fallback_dir"
    set wallpaper_dir "$fallback_dir"
end

if not type -q awww; or not test -d "$wallpaper_dir"
    exit 0
end

if not pgrep -x awww-daemon >/dev/null 2>&1
    awww-daemon </dev/null >/dev/null 2>&1 &
    disown
end

for _ in (seq 1 30)
    if awww query >/dev/null 2>&1
        break
    end
    sleep 0.1
end

set -l walls (find "$wallpaper_dir" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
if test (count $walls) -eq 0
    exit 0
end

for display in (hyprctl monitors -j 2>/dev/null | jq -r '.[].name')
    set -l pick (printf '%s\n' $walls | shuf -n 1)
    if test -n "$pick"
        awww img "$pick" \
            --outputs "$display" \
            --transition-type grow \
            --transition-step 30 \
            --transition-fps 60
    end
end

#!/run/current-system/sw/bin/env fish

set WALLPAPER_DIR "$HOME/nixos-config/dots/hypr/walls"

if not pgrep -x "awww-daemon" >/dev/null
    awww-daemon >/dev/null 2>&1 &
end

for i in (seq 1 20)
    if awww query >/dev/null 2>&1
        break
    end
    sleep 0.15
end

for display in (hyprctl monitors -j | jq -r '.[].name')
    set wallpaper (find "$WALLPAPER_DIR" -type f | shuf -n 1)
    if test -n "$wallpaper"
        awww img "$wallpaper"             --outputs "$display"             --transition-type grow             --transition-step 30             --transition-fps 60
    end
end

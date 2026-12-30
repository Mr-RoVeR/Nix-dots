#!/usr/bin/env fish

if pgrep -x rofi >/dev/null 2>&1; or pgrep -x .rofi-wrapped >/dev/null 2>&1
    pkill -x rofi >/dev/null 2>&1; or true
    pkill -x .rofi-wrapped >/dev/null 2>&1; or true
    exit 0
end

set -l dir (realpath (dirname (status filename)))
set -l theme "style"
set -l mode "drun"
if test (count $argv) -ge 1; and test -n "$argv[1]"
    set mode "$argv[1]"
end

set -l os_id "linux"
set -l os_name "Linux"
set -l os_version ""
if test -r /etc/os-release
    while read -l line
        if string match -qr '^ID=' -- "$line"
            set os_id (string replace -r '^ID=' '' -- "$line" | string trim -c '"')
        else if string match -qr '^NAME=' -- "$line"
            set os_name (string replace -r '^NAME=' '' -- "$line" | string trim -c '"')
        else if string match -qr '^VERSION_ID=' -- "$line"
            set os_version (string replace -r '^VERSION_ID=' '' -- "$line" | string trim -c '"')
        end
    end < /etc/os-release
end

set -l distro_spaced (string upper -- "$os_name" | sed 's/./& /g; s/ $//')

set -l wm "Wayland"
if set -q HYPRLAND_INSTANCE_SIGNATURE; and test -n "$HYPRLAND_INSTANCE_SIGNATURE"
    set wm "Hyprland"
else if set -q XDG_CURRENT_DESKTOP; and test -n "$XDG_CURRENT_DESKTOP"
    set wm "$XDG_CURRENT_DESKTOP"
end

set -l env_info "init"
if test "$os_id" = "nixos"
    set -l gen (readlink /nix/var/nix/profiles/system 2>/dev/null | sed -n 's/.*system-\([0-9]\+\)-link/\1/p')
    if test -z "$gen"
        set gen "?"
    end
    set env_info "Gen $gen"
else if test -d /run/systemd/system
    set env_info "systemd"
else if test -d /run/openrc
    set env_info "OpenRC"
end

set -l kernel (uname -r | cut -d'-' -f1)
set -l up_raw (cat /proc/uptime)
set -l up_sec (string split ' ' -- "$up_raw")[1]
set -l up_int (string split '.' -- "$up_sec")[1]
set -l up_h (math -s0 "$up_int / 3600")
set -l up_m (math -s0 "($up_int % 3600) / 60")

set -l ver_part ""
if test -n "$os_version"
    set ver_part "$os_version · "
end
set -l stats (printf '%s%s · up %sh %sm' "$ver_part" "$kernel" "$up_h" "$up_m")

exec rofi \
    -show "$mode" \
    -config "$dir/config.rasi" \
    -theme "$dir/$theme.rasi" \
    -theme-str "icon-logo      { filename: \"$dir/nix-logo.png\"; }" \
    -theme-str "textbox-distro { str: \"$distro_spaced\"; }" \
    -theme-str "textbox-sub    { str: \"$wm · $env_info\"; }" \
    -theme-str "textbox-stats  { str: \"$stats\"; }"

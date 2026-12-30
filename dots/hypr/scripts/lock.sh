#!/usr/bin/env fish

if pgrep -x hyprlock >/dev/null 2>&1; or pgrep -x .hyprlock-wrapped >/dev/null 2>&1
    exit 0
end

if not type -q hyprlock
    loginctl lock-session >/dev/null 2>&1; or true
    exit 0
end

set -l dunst_paused "false"
if type -q dunstctl
    set -l status_out (dunstctl is-paused 2>/dev/null)
    if test -n "$status_out"
        set dunst_paused "$status_out"
    end
    dunstctl set-paused true >/dev/null 2>&1; or true
end

hyprlock

if test "$dunst_paused" != "true"; and type -q dunstctl
    dunstctl set-paused false >/dev/null 2>&1; or true
end

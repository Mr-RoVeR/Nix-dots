#!/usr/bin/env bash
set -uo pipefail

case "${1:-}" in
    cpu)
        read -r _ u1 n1 s1 i1 w1 q1 sq1 _ < /proc/stat
        sleep 0.25
        read -r _ u2 n2 s2 i2 w2 q2 sq2 _ < /proc/stat
        idle1=$((i1 + w1)); idle2=$((i2 + w2))
        tot1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1))
        tot2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2))
        dt=$((tot2 - tot1)); di=$((idle2 - idle1))
        [ "$dt" -gt 0 ] && echo $(( (100 * (dt - di)) / dt )) || echo 0
        ;;

    ram)
        awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf "%d\n", (t-a)*100/t}' /proc/meminfo
        ;;

    temp)
        for z in /sys/class/thermal/thermal_zone*; do
            [ -r "$z/type" ] || continue
            t="$(cat "$z/type")"
            if [[ "$t" == *"x86_pkg_temp"* ]] || [[ "$t" == *"TCPU"* ]]; then
                awk '{printf "%d\n", $1/1000}' "$z/temp"
                exit 0
            fi
        done
        if [ -r /sys/class/thermal/thermal_zone0/temp ]; then
            awk '{printf "%d\n", $1/1000}' /sys/class/thermal/thermal_zone0/temp
        else
            echo 45
        fi
        ;;

    disk)
        df -P / | awk 'NR==2 {gsub("%","",$5); print $5}'
        ;;

    battery)
        bat="/sys/class/power_supply/BAT0"
        if [ ! -d "$bat" ]; then
            echo '{"percent":100,"status":"Full","icon":"󰁹","power":"0.0W","class":"good"}'
            exit 0
        fi
        cap="$(cat "$bat/capacity" 2>/dev/null || echo 100)"
        status="$(cat "$bat/status" 2>/dev/null || echo Unknown)"
        power="0.0W"
        [ -r "$bat/power_now" ] && power="$(awk '{printf "%.1fW", $1/1000000}' "$bat/power_now")"
        icon="󰁹"; cls="good"
        if [ "$status" = "Charging" ]; then
            icon="󰂄"; cls="charging"
        elif [ "$cap" -le 15 ]; then icon="󰁺"; cls="critical"
        elif [ "$cap" -le 30 ]; then icon="󰁼"; cls="warning"
        elif [ "$cap" -le 60 ]; then icon="󰁿"; cls="mid"
        fi
        printf '{"percent":%d,"status":"%s","icon":"%s","power":"%s","class":"%s"}\n' \
            "$cap" "$status" "$icon" "$power" "$cls"
        ;;

    brightness)
        if command -v brightnessctl >/dev/null 2>&1; then
            brightnessctl -m 2>/dev/null | awk -F, '{gsub("%","",$4); print $4}'
        elif [ -r /sys/class/backlight/intel_backlight/brightness ]; then
            cur="$(cat /sys/class/backlight/intel_backlight/brightness)"
            max="$(cat /sys/class/backlight/intel_backlight/max_brightness)"
            echo $(( cur * 100 / max ))
        else
            echo 70
        fi
        ;;

    network)
        if command -v nmcli >/dev/null 2>&1; then
            ssid="$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1=="yes"{print $2; exit}')"
            if [ -n "$ssid" ]; then
                jq -nc --arg s "$ssid" '{connected:true,ssid:$s,icon:"󰤨"}'
                exit 0
            fi
            eth="$(nmcli -t -f TYPE,STATE dev 2>/dev/null | awk -F: '$1=="ethernet" && $2=="connected"{print "Ethernet"; exit}')"
            if [ -n "$eth" ]; then
                echo '{"connected":true,"ssid":"Ethernet","icon":"󰈀"}'
                exit 0
            fi
        fi
        echo '{"connected":false,"ssid":"Offline","icon":"󰤮"}'
        ;;

    toggle-wifi)
        if command -v nmcli >/dev/null 2>&1; then
            state="$(nmcli radio wifi)"
            if [ "$state" = "enabled" ]; then nmcli radio wifi off; else nmcli radio wifi on; fi
            sleep 0.5
            eww update network="$("$0" network)"
        fi
        ;;

    profile)
        if command -v powerprofilesctl >/dev/null 2>&1; then
            p="$(powerprofilesctl get 2>/dev/null || echo balanced)"
            case "$p" in
                performance) icon="" ;;
                power-saver) icon="" ;;
                *)           icon="" ;;
            esac
            printf '{"profile":"%s","icon":"%s"}\n' "$p" "$icon"
        else
            echo '{"profile":"balanced","icon":""}'
        fi
        ;;

    cycle-profile)
        if command -v powerprofilesctl >/dev/null 2>&1; then
            cur="$(powerprofilesctl get 2>/dev/null || echo balanced)"
            case "$cur" in
                power-saver) next="balanced" ;;
                balanced)    next="performance" ;;
                *)           next="power-saver" ;;
            esac
            powerprofilesctl set "$next"
            eww update power_prof="$("$0" profile)"
        fi
        ;;

    host)
        gen="$(readlink /nix/var/nix/profiles/system 2>/dev/null | grep -oE '[0-9]+' || echo '?')"
        kern="$(uname -r | cut -d'-' -f1)"
        read -r up _ < /proc/uptime
        up_i="${up%.*}"
        up_s="$((up_i / 3600))h $(((up_i % 3600) / 60))m"
        jq -nc --arg u "$USER" --arg g "$gen" --arg k "$kern" --arg up "$up_s" \
            '{user:$u,gen:$g,kernel:$k,uptime:$up}'
        ;;

    screenshot)
        sleep 0.25
        if command -v satty >/dev/null 2>&1; then
            grim -g "$(slurp)" - | satty --filename - --copy-command wl-copy
        else
            grim -g "$(slurp)" - | wl-copy
        fi
        ;;

    clipboard)
        if command -v cliphist >/dev/null 2>&1; then
            cliphist list | rofi -dmenu -p "Clipboard" -theme "$HOME/nixos-config/dots/rofi/style.rasi" | cliphist decode | wl-copy
        fi
        ;;
esac

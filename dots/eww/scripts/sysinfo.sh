#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C

EWW_CFG="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
EWW_BIN=(eww --config "$EWW_CFG")

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send "$1" "$2" || true
}

clamp_percent() {
    local value="${1:-0}"
    value="${value%%.*}"
    [[ "$value" =~ ^[0-9]+$ ]] || value=0
    (( value < 0 )) && value=0
    (( value > 100 )) && value=100
    printf '%s' "$value"
}

get_dbus_profile() {
    command -v busctl >/dev/null 2>&1 || return 1
    local out=""
    out="$(busctl get-property \
        org.freedesktop.UPower.PowerProfiles \
        /org/freedesktop/UPower/PowerProfiles \
        org.freedesktop.UPower.PowerProfiles \
        ActiveProfile 2>/dev/null | awk -F'"' '{print $2}')"
    if [[ -z "$out" ]]; then
        out="$(busctl get-property \
            net.hadess.PowerProfiles \
            /net/hadess/PowerProfiles \
            net.hadess.PowerProfiles \
            ActiveProfile 2>/dev/null | awk -F'"' '{print $2}')"
    fi
    [[ -n "$out" ]] && printf '%s' "$out"
}

set_dbus_profile() {
    local target="$1"
    command -v busctl >/dev/null 2>&1 || return 1
    busctl set-property \
        org.freedesktop.UPower.PowerProfiles \
        /org/freedesktop/UPower/PowerProfiles \
        org.freedesktop.UPower.PowerProfiles \
        ActiveProfile s "$target" >/dev/null 2>&1 ||
    busctl set-property \
        net.hadess.PowerProfiles \
        /net/hadess/PowerProfiles \
        net.hadess.PowerProfiles \
        ActiveProfile s "$target" >/dev/null 2>&1
}

get_profile() {
    local profile=""
    if command -v powerprofilesctl >/dev/null 2>&1; then
        profile="$(powerprofilesctl get 2>/dev/null || true)"
    fi
    if [[ -z "$profile" ]]; then
        profile="$(get_dbus_profile 2>/dev/null || true)"
    fi
    if [[ -z "$profile" ]] && command -v tuned-adm >/dev/null 2>&1; then
        profile="$(tuned-adm active 2>/dev/null | awk -F': ' '{print $2}')"
    fi
    printf '%s' "${profile:-balanced}"
}

set_profile() {
    local target="$1" tuned_target="$1"

    if command -v powerprofilesctl >/dev/null 2>&1 &&
       powerprofilesctl set "$target" >/dev/null 2>&1; then
        return 0
    fi

    if set_dbus_profile "$target"; then
        return 0
    fi

    if command -v tuned-adm >/dev/null 2>&1; then
        [[ "$target" == "power-saver" ]] && tuned_target="powersave"
        [[ "$target" == "performance" ]] && tuned_target="throughput-performance"
        tuned-adm profile "$tuned_target" >/dev/null 2>&1 ||
            pkexec tuned-adm profile "$tuned_target" >/dev/null 2>&1
        return $?
    fi

    return 1
}

get_nixos_generation() {
    local profile="${NIXOS_SYSTEM_PROFILE:-/nix/var/nix/profiles/system}"
    local target="" name="" generation="" current="" candidate="" resolved=""

    if [[ -L "$profile" ]]; then
        target="$(readlink -- "$profile" 2>/dev/null || true)"
        name="${target##*/}"
        if [[ "$name" =~ ^system-([0-9]+)-link$ ]]; then
            printf '%s' "${BASH_REMATCH[1]}"
            return 0
        fi
    fi

    if command -v nix-env >/dev/null 2>&1 && [[ -e "$profile" ]]; then
        generation="$(nix-env --list-generations --profile "$profile" 2>/dev/null | awk '$NF == "(current)" { print $1; exit }')"
        if [[ "$generation" =~ ^[0-9]+$ ]]; then
            printf '%s' "$generation"
            return 0
        fi
    fi

    current="$(readlink -f /run/current-system 2>/dev/null || true)"
    if [[ -n "$current" ]]; then
        for candidate in "${profile%/*}"/system-*-link; do
            [[ -e "$candidate" ]] || continue
            name="${candidate##*/}"
            [[ "$name" =~ ^system-([0-9]+)-link$ ]] || continue
            generation="${BASH_REMATCH[1]}"
            resolved="$(readlink -f "$candidate" 2>/dev/null || true)"
            if [[ "$resolved" == "$current" ]]; then
                printf '%s' "$generation"
                return 0
            fi
        done
    fi

    printf '?'
}

case "${1:-}" in
    cpu)
        first="$(awk '$1 == "cpu" { total=$2+$3+$4+$5+$6+$7+$8+$9; idle=$5+$6; printf "%.0f %.0f\n", total, idle; exit }' /proc/stat)"
        sleep 0.25
        second="$(awk '$1 == "cpu" { total=$2+$3+$4+$5+$6+$7+$8+$9; idle=$5+$6; printf "%.0f %.0f\n", total, idle; exit }' /proc/stat)"
        read -r total1 idle1 <<< "$first"
        read -r total2 idle2 <<< "$second"
        dt=$((total2 - total1))
        di=$((idle2 - idle1))
        if (( dt > 0 )); then
            usage=$(( (100 * (dt - di)) / dt ))
            (( usage < 0 )) && usage=0
            (( usage > 100 )) && usage=100
            printf '%s\n' "$usage"
        else
            printf '0\n'
        fi
        ;;

    ram)
        awk '
            $1 == "MemTotal:" { total=$2 }
            $1 == "MemAvailable:" { available=$2 }
            END {
                if (total > 0) {
                    used=(total-available)*100/total
                    if (used < 0) used=0
                    if (used > 100) used=100
                    printf "%d\n", used
                } else {
                    print 0
                }
            }
        ' /proc/meminfo
        ;;

    temp)
        temperature=""

        for hwmon in /sys/class/hwmon/hwmon*; do
            [[ -r "$hwmon/name" ]] || continue
            sensor="$(<"$hwmon/name")"
            case "$sensor" in
                coretemp|k10temp|zenpower|cpu_thermal)
                    for input in "$hwmon"/temp*_input; do
                        [[ -r "$input" ]] || continue
                        label_file="${input%_input}_label"
                        label=""
                        [[ -r "$label_file" ]] && label="$(<"$label_file")"
                        if [[ "$label" =~ (Package|Tdie|Tctl|CPU) ]] || [[ -z "$label" ]]; then
                            temperature="$(awk '{printf "%d", $1/1000}' "$input")"
                            break 2
                        fi
                    done
                    ;;
            esac
        done

        if [[ -z "$temperature" ]]; then
            for zone in /sys/class/thermal/thermal_zone*; do
                [[ -r "$zone/type" && -r "$zone/temp" ]] || continue
                zone_type="$(<"$zone/type")"
                if [[ "$zone_type" =~ (x86_pkg_temp|cpu|CPU|TCPU) ]]; then
                    temperature="$(awk '{printf "%d", $1/1000}' "$zone/temp")"
                    break
                fi
            done
        fi
        printf '%s\n' "${temperature:-N/A}"
        ;;

    disk)
        df -P / 2>/dev/null | awk 'NR == 2 { gsub(/%/, "", $5); if ($5 ~ /^[0-9]+$/) print $5; else print 0; found=1 } END { if (!found) print 0 }'
        ;;

    battery)
        battery_dir=""
        for candidate in /sys/class/power_supply/BAT*; do
            [[ -d "$candidate" && -r "$candidate/capacity" ]] || continue
            battery_dir="$candidate"
            break
        done

        if [[ -z "$battery_dir" ]]; then
            jq -nc '{percent:0,status:"Unavailable",icon:"󰂑",power:"N/A",class:"unavailable"}'
            exit 0
        fi

        capacity="$(<"$battery_dir/capacity")"
        capacity="$(clamp_percent "$capacity")"
        status="$(cat "$battery_dir/status" 2>/dev/null || printf 'Unknown')"

        power="0.0W"
        if [[ -r "$battery_dir/power_now" ]]; then
            power="$(awk '{value=$1; if (value < 0) value=-value; printf "%.1fW", value/1000000}' "$battery_dir/power_now")"
        elif [[ -r "$battery_dir/current_now" && -r "$battery_dir/voltage_now" ]]; then
            power="$(awk '
                NR == 1 { current=$1 }
                NR == 2 { voltage=$1 }
                END {
                    if (current < 0) current=-current
                    if (voltage < 0) voltage=-voltage
                    printf "%.1fW", current*voltage/1000000000000
                }
            ' "$battery_dir/current_now" "$battery_dir/voltage_now")"
        fi

        icon="󰁹"
        class="good"
        if [[ "$status" == "Charging" ]]; then
            icon="󰂄"
            class="charging"
        elif [[ "$status" == "Full" || "$status" == "Not charging" ]]; then
            icon="󰚥"
            class="plugged"
        elif (( capacity <= 15 )); then
            icon="󰁺"
            class="critical"
        elif (( capacity <= 30 )); then
            icon="󰁼"
            class="warning"
        elif (( capacity <= 60 )); then
            icon="󰁿"
            class="mid"
        fi

        jq -nc \
            --argjson percent "$capacity" \
            --arg status "$status" \
            --arg icon "$icon" \
            --arg power "$power" \
            --arg class "$class" \
            '{percent:$percent,status:$status,icon:$icon,power:$power,class:$class}'
        ;;

    brightness)
        value=""
        if command -v brightnessctl >/dev/null 2>&1; then
            value="$(brightnessctl -m -c backlight 2>/dev/null | awk -F, 'NR == 1 { gsub(/%/, "", $4); if ($4 ~ /^[0-9]+$/) print $4; exit }')"
        fi

        if [[ ! "$value" =~ ^[0-9]+$ ]]; then
            for device in /sys/class/backlight/*; do
                [[ -r "$device/brightness" && -r "$device/max_brightness" ]] || continue
                current="$(<"$device/brightness")"
                maximum="$(<"$device/max_brightness")"
                if [[ "$current" =~ ^[0-9]+$ && "$maximum" =~ ^[0-9]+$ ]] && (( maximum > 0 )); then
                    value=$((current * 100 / maximum))
                    break
                fi
            done
        fi
        printf '%s\n' "$(clamp_percent "${value:-0}")"
        ;;

    set-brightness)
        target="$(clamp_percent "${2:-50}")"
        (( target < 5 )) && target=5
        if command -v brightnessctl >/dev/null 2>&1; then
            brightnessctl -c backlight set "${target}%" >/dev/null 2>&1 || true
            "${EWW_BIN[@]}" update "brightness=${target}" >/dev/null 2>&1 || true
        else
            notify "Brightness" "brightnessctl is not installed"
        fi
        ;;

    step-brightness)
        dir="${2:-up}"
        if command -v brightnessctl >/dev/null 2>&1; then
            if [[ "$dir" == "up" ]]; then
                brightnessctl -c backlight set +5% >/dev/null 2>&1 || true
            else
                brightnessctl -c backlight -n 5% set 5%- >/dev/null 2>&1 || true
            fi
            "${EWW_BIN[@]}" update "brightness=$("$0" brightness)" >/dev/null 2>&1 || true
        else
            notify "Brightness" "brightnessctl is not installed"
        fi
        ;;

    set-volume)
        target="$(clamp_percent "${2:-50}")"
        if command -v wpctl >/dev/null 2>&1; then
            wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ "${target}%" >/dev/null 2>&1 || true
        fi
        ;;

    step-volume)
        dir="${2:-up}"
        if command -v wpctl >/dev/null 2>&1; then
            if [[ "$dir" == "up" ]]; then
                wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ >/dev/null 2>&1 || true
            else
                wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- >/dev/null 2>&1 || true
            fi
        fi
        ;;

    toggle-mute)
        if command -v wpctl >/dev/null 2>&1; then
            wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle >/dev/null 2>&1 || true
        fi
        ;;

    network)
        connected="false"
        ssid="Offline"
        icon="󰤮"

        if command -v nmcli >/dev/null 2>&1; then
            while IFS=: read -r device type state; do
                [[ "$state" == connected* ]] || continue
                case "$type" in
                    wifi)
                        connection="$(nmcli -g GENERAL.CONNECTION device show "$device" 2>/dev/null | head -n1)"
                        wireless_ssid=""
                        if [[ -n "$connection" && "$connection" != "--" ]]; then
                            wireless_ssid="$(nmcli -g 802-11-wireless.ssid connection show id "$connection" 2>/dev/null | head -n1)"
                        fi
                        if [[ "$wireless_ssid" == "--" ]]; then
                            wireless_ssid=""
                        fi
                        if [[ -z "$wireless_ssid" ]] && command -v iwgetid >/dev/null 2>&1; then
                            wireless_ssid="$(iwgetid -r "$device" 2>/dev/null || true)"
                        fi
                        connected="true"
                        ssid="${wireless_ssid:-Wi-Fi}"
                        icon="󰤨"
                        break
                        ;;
                    ethernet)
                        connected="true"
                        ssid="Ethernet"
                        icon="󰈀"
                        break
                        ;;
                esac
            done < <(nmcli -t --escape no -f DEVICE,TYPE,STATE device status 2>/dev/null)
        fi

        jq -nc --argjson connected "$connected" --arg ssid "$ssid" --arg icon "$icon" \
            '{connected:$connected,ssid:$ssid,icon:$icon}'
        ;;

    toggle-wifi)
        if command -v nmcli >/dev/null 2>&1; then
            state="$(nmcli radio wifi 2>/dev/null || true)"
            if [[ "$state" == "enabled" ]]; then
                nmcli radio wifi off
            else
                nmcli radio wifi on
            fi
            sleep 0.3
            "${EWW_BIN[@]}" update "network=$("$0" network)" >/dev/null 2>&1 || true
        else
            notify "Wi-Fi" "NetworkManager (nmcli) is not available"
            exit 1
        fi
        ;;

    bluetooth)
        if command -v bluetoothctl >/dev/null 2>&1 && bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
            jq -nc '{powered:true,icon:"󰂯",label:"Bluetooth"}'
        else
            jq -nc '{powered:false,icon:"󰂲",label:"BT Off"}'
        fi
        ;;

    toggle-bt)
        if [[ -x "$HOME/.config/hypr/scripts/toggle_bluetooth.sh" ]]; then
            "$HOME/.config/hypr/scripts/toggle_bluetooth.sh"
        elif command -v bluetoothctl >/dev/null 2>&1; then
            if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
                bluetoothctl power off >/dev/null 2>&1
            else
                command -v rfkill >/dev/null 2>&1 && rfkill unblock bluetooth 2>/dev/null || true
                bluetoothctl power on >/dev/null 2>&1
            fi
        else
            notify "Bluetooth" "bluetoothctl is not available"
            exit 1
        fi
        sleep 0.3
        "${EWW_BIN[@]}" update "bt_status=$("$0" bluetooth)" >/dev/null 2>&1 || true
        ;;

    mic)
        if command -v wpctl >/dev/null 2>&1 && wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q 'MUTED'; then
            printf 'true\n'
        else
            printf 'false\n'
        fi
        ;;

    toggle-mic)
        if command -v wpctl >/dev/null 2>&1; then
            wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle 2>/dev/null || true
            "${EWW_BIN[@]}" update "mic_muted=$("$0" mic)" >/dev/null 2>&1 || true
        else
            notify "Microphone" "wpctl is not available"
        fi
        ;;

    profile)
        profile="$(get_profile)"
        case "$profile" in
            *performance*) icon="" ;;
            *power-saver*|*powersave*) icon="" ;;
            *) icon="" ;;
        esac
        jq -nc --arg profile "$profile" --arg icon "$icon" '{profile:$profile,icon:$icon}'
        ;;

    cycle-profile)
        current="$(get_profile)"
        case "$current" in
            *power-saver*|*powersave*) next="balanced" ;;
            *balanced*) next="performance" ;;
            *) next="power-saver" ;;
        esac
        if ! set_profile "$next"; then
            notify "Power profile" "No supported power profile service was found"
        fi
        "${EWW_BIN[@]}" update "power_prof=$("$0" profile)" >/dev/null 2>&1 || true
        ;;

    host)
        generation="$(get_nixos_generation)"
        kernel="$(uname -r)"
        hostname_val="$(uname -n 2>/dev/null || printf 'nixos')"
        read -r uptime_seconds _ < /proc/uptime
        uptime_integer="${uptime_seconds%.*}"
        uptime_text="$((uptime_integer / 3600))h $(((uptime_integer % 3600) / 60))m"
        jq -nc \
            --arg user "${USER:-$(id -un)}" \
            --arg host "$hostname_val" \
            --arg gen "$generation" \
            --arg kernel "$kernel" \
            --arg uptime "$uptime_text" \
            '{user:$user,host:$host,gen:$gen,kernel:$kernel,uptime:$uptime}'
        ;;

    screenshot)
        "$EWW_CFG/scripts/menu.sh" close
        if [[ -x "$HOME/.config/hypr/scripts/screenshot.sh" ]]; then
            nohup bash -c 'sleep 0.25; exec "$1" area' _ "$HOME/.config/hypr/scripts/screenshot.sh" </dev/null >/dev/null 2>&1 &
            exit 0
        fi
        for tool in grim slurp wl-copy; do
            if ! command -v "$tool" >/dev/null 2>&1; then
                notify "Screenshot" "$tool is not installed"
                exit 1
            fi
        done
        nohup bash -c '
            sleep 0.25
            area="$(slurp)" || exit 0
            [ -n "$area" ] || exit 0
            directory="$HOME/Pictures/Screenshots"
            mkdir -p "$directory"
            file="$directory/Screenshot-$(date +%F_%H-%M-%S).png"
            if command -v satty >/dev/null 2>&1; then
                grim -g "$area" - | satty --filename - --copy-command wl-copy --output-filename "$file"
            else
                grim -g "$area" "$file" && wl-copy < "$file" &&
                    notify-send -t 1500 "Screenshot" "Saved and copied to clipboard"
            fi
        ' </dev/null >/dev/null 2>&1 &
        ;;

    colorpicker)
        "$EWW_CFG/scripts/menu.sh" close
        if ! command -v hyprpicker >/dev/null 2>&1; then
            notify "Color picker" "hyprpicker is not installed"
            exit 1
        fi
        nohup bash -c '
            sleep 0.25
            color="$(hyprpicker -a)" || exit 0
            [ -n "$color" ] && notify-send -t 2000 "Color picked" "$color copied to clipboard"
        ' </dev/null >/dev/null 2>&1 &
        ;;

    clipboard)
        "$EWW_CFG/scripts/menu.sh" close
        if [[ -x "$HOME/.config/hypr/scripts/clipboard.sh" ]]; then
            nohup bash -c 'sleep 0.15; exec "$1"' _ "$HOME/.config/hypr/scripts/clipboard.sh" </dev/null >/dev/null 2>&1 &
            exit 0
        fi
        for tool in cliphist rofi wl-copy; do
            if ! command -v "$tool" >/dev/null 2>&1; then
                notify "Clipboard" "$tool is not installed"
                exit 1
            fi
        done
        nohup bash -c '
            sleep 0.15
            list="$(cliphist list 2>/dev/null)"
            if [ -z "$list" ]; then
                notify-send -t 2000 "Clipboard" "History is empty. Start wl-paste --watch cliphist store."
                exit 0
            fi
            theme=""
            if [ -f "$HOME/.config/rofi/style.rasi" ]; then
                theme="$HOME/.config/rofi/style.rasi"
            elif [ -f "$HOME/nixos-config/dots/rofi/style.rasi" ]; then
                theme="$HOME/nixos-config/dots/rofi/style.rasi"
            fi
            if [ -n "$theme" ]; then
                selection="$(printf "%s\n" "$list" | rofi -dmenu -p "Clipboard" -theme "$theme")" || exit 0
            else
                selection="$(printf "%s\n" "$list" | rofi -dmenu -p "Clipboard")" || exit 0
            fi
            [ -n "$selection" ] && printf "%s\n" "$selection" | cliphist decode | wl-copy
        ' </dev/null >/dev/null 2>&1 &
        ;;

    *)
        printf 'Usage: %s {cpu|ram|temp|disk|battery|brightness|set-brightness|step-brightness|set-volume|step-volume|toggle-mute|network|toggle-wifi|bluetooth|toggle-bt|mic|toggle-mic|profile|cycle-profile|host|screenshot|colorpicker|clipboard}\n' "$0" >&2
        exit 2
        ;;
esac

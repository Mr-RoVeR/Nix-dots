#!/usr/bin/env fish

function notify_bt
    if type -q notify-send
        notify-send $argv
    end
end

if not type -q bluetoothctl
    notify_bt "Bluetooth" "bluetoothctl is not installed"
    exit 1
end

if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'
    bluetoothctl power off >/dev/null 2>&1
    notify_bt -e -u low "Bluetooth Disabled" "Bluetooth has been turned off"
else
    if type -q rfkill
        rfkill unblock bluetooth 2>/dev/null; or true
    end
    if bluetoothctl power on >/dev/null 2>&1
        notify_bt -e -u low "Bluetooth Enabled" "Bluetooth has been turned on"
    else
        notify_bt -u normal "Bluetooth" "Couldn't turn Bluetooth on"
        exit 1
    end
end

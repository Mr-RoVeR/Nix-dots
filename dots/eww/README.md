# Eww / Waybar desktop bars

This directory contains the Eww configuration and helper scripts. The matching
Waybar configuration lives beside it at `../waybar`.

## Start

Run from the dotfiles repository root:

```bash
./dots/eww/launch.sh        # Eww bar (default)
./dots/eww/launch.sh eww    # explicitly select Eww
./dots/eww/launch.sh waybar # select Waybar instead
```

The launcher stops the other bar before starting the selected one. Eww is
started with this directory as its explicit config path, so helper scripts use
the same daemon even when the default `~/.config/eww` points elsewhere.

The fixed archive is rooted at `dots/`, so extract it into the repository root:

```bash
tar -xzf eww-waybar-fixed.tar.gz -C ~/nixos-config
```

## Main dependencies

- Eww built with Wayland support, or Waybar for the alternative bar.
- Hyprland and `hyprctl`.
- `jq` for the structured system data and workspace list.
- `socat` for event-driven Hyprland workspace/window updates. Without it, the
  workspace indicator polls the active workspace every 200 ms and occupancy
  once per second, avoiding the old multi-second visual lag.
- `wpctl` (WirePlumber) and optionally `pactl` for live volume events.
- `brightnessctl` for backlight control.
- NetworkManager (`nmcli`) for Wi-Fi state and toggling.
- `bluetoothctl` for Bluetooth state and toggling.

Optional UI actions use tools such as `kitty`, `btop`, `nmtui`,
`blueman-manager`, `pavucontrol`, `dunstctl`, `notify-send`, `grim`, `slurp`,
`wl-copy`, `wl-paste`, `cliphist`, `rofi`, `satty`, `hyprpicker`, `nwg-bar`, and
`hyprlock`. The Eww launcher button also expects the existing
`dots/rofi/launcher.sh` from the rest of the dotfiles repository. Power-profile
display and switching uses `powerprofilesctl` / the Power Profiles D-Bus
service, with `tuned-adm` as a fallback. NixOS generation display reads the
active `system-N-link` profile symlink first, so it does not depend on
`nix-env` being installed.

## Validation notes

The shell scripts are Bash syntax-checked, the Waybar configuration is parsed
as JSON, and the structured script outputs are checked as JSON. Eww and Waybar
runtime parsing and visual behavior still need to be checked on the target
Hyprland session because those desktop binaries and the graphical session are
not available in a non-desktop validation environment.

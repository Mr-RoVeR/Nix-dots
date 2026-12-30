function cleanup --description 'Collect unused Nix store paths (replaces Arch pacman cleanup)'
    nix-collect-garbage -d
end

function livs --description 'Start live-server on chosen IPv4 with installed browser'
    if not type -q live-server
        set_color yellow
        echo "Error: live-server not found."
        set_color normal
        return 1
    end

    set -l host (read -P "Enter IPv4 address (Default: 127.0.0.1): ")
    if test -z "$host"
        set host "127.0.0.1"
    end

    set -l browser ""
    if set -q BROWSER; and test -n "$BROWSER"
        set browser "$BROWSER"
    else
        for candidate in brave chromium firefox google-chrome-stable
            if type -q "$candidate"
                set browser "$candidate"
                break
            end
        end
    end

    echo "Starting Live Server on http://$host:5500..."
    if test -n "$browser"
        live-server --host=$host --port=5500 --browser="$browser"
    else
        live-server --host=$host --port=5500
    end
end

function snappit --description 'Create manual snapper snapshot on Btrfs root'
    set -l fs_type (findmnt -n -o FSTYPE -T /)

    if test "$fs_type" != "btrfs"
        set_color red
        echo "Error: Root filesystem is $fs_type."
        echo "Snapper snapshots require Btrfs. Terminating..."
        set_color normal
        return 1
    end

    set -l description (read -P "Enter snapshot description: ")
    if test -z "$description"
        set description "Manual snapshot"
    end

    sudo snapper -c root create -d "$description"
end

function nixclean --description 'Delete old generations, collect garbage, refresh boot entries'
    sudo nix-collect-garbage -d
    nix-collect-garbage -d
    sudo nixos-rebuild boot --flake ~/nixos-config#NixOS
end

function !hypr --description 'Start Hyprland safely from a TTY with error logging'
    if test -n "$WAYLAND_DISPLAY"; or test -n "$DISPLAY"
        set_color yellow
        echo "A graphical session is already running. Log out to a TTY first, then run !hypr."
        set_color normal
        return 1
    end

    mkdir -p "$HOME/.local/state"
    set -l log_file "$HOME/.local/state/hypr-start.log"

    if type -q start-hyprland
        dbus-run-session start-hyprland 2>"$log_file"
    else if type -q Hyprland
        dbus-run-session Hyprland 2>"$log_file"
    else
        set_color red
        echo "Neither start-hyprland nor Hyprland was found in PATH."
        set_color normal
        return 127
    end

    set -l rc $status
    if test $rc -ne 0
        set_color red
        echo "Hyprland exited with status $rc. Last 25 lines of $log_file:"
        set_color normal
        tail -n 25 "$log_file"
    end
    return $rc
end

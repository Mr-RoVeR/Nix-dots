{ pkgs, ... }: {
  home.packages = with pkgs; [
    awww
    waybar
    eww
    yazi
    grim
    slurp
    aria2
    deno
    hypridle
    hyprpicker
    cliphist
    libreoffice-fresh
    wl-clipboard
    dunst
    thunar
    iwd
    pavucontrol
    nwg-look
    nwg-bar
    kitty
    mpv

  ];
}

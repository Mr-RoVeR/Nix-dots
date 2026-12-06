{ pkgs, ... }: {
  home.packages = with pkgs; [
    awww
    waybar
    yazi
    grim
    slurp
    aria2
    deno
    hypridle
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

{ pkgs, ... }: {
  programs.git.enable = true;
  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };

  home.packages = with pkgs; [
    jq
    htop
    eza
    ripgrep
    ugrep
    unzip
    tree
    fastfetch
    fish
    starship
    libtool
    cmake
    gnumake
    tmux
    fd
    bat
    fzf
    btop
  ];
}

{ pkgs, ... }:
{
  home.packages = with pkgs; [
    rustc
    cargo
    go
    nodejs
    python3
    python3Packages.pip
    clang

  ];

}

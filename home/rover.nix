{ username, ... }:
{
  imports = [
    ./home-modules/user-pkgs.nix
    ./home-modules/user-pkgs-dec.nix
    ./home-modules/dotfiles.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";
  };
}

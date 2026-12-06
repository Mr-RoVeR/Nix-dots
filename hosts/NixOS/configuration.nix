{ ... }:

{
  imports = [
    ./host-modules/boot.nix
    ./host-modules/Nix.nix
    ./host-modules/locale.nix
    ./host-modules/users.nix
    ./host-modules/host-pkgs.nix
    ./hardware-configuration.nix
  ];
  system.stateVersion = "26.05";

}

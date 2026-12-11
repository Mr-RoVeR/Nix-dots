{ pkgs, ... }:
{
  services.fwupd.enable = true;
  environment.systemPackages = with pkgs; [
    wget
    git
    nix-search-cli
    papirus-icon-theme
    hyprpolkitagent
    brightnessctl
    nwg-displays
    dmidecode
    fwupd
    efibootmgr
  ];
}

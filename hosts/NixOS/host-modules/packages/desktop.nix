{ pkgs, ... }:
{
  programs.hyprlock.enable = true;
  programs.dconf.enable = true;
  security.polkit.enable = true;
  services.blueman.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.libinput.enable = true;
  services.printing.enable = false;

  programs.fish.enable = true;
  programs.hyprland.enable = true;

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [ intel-media-driver ];
  };
}

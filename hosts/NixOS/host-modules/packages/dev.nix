{ pkgs, ... }:

{
  documentation.man.enable = true;
  environment.systemPackages = with pkgs; [
    man-pages
    man-pages-posix

  ];
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
}

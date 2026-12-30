{ pkgs, ... }: {
  home.packages = with pkgs; [
    ffmpeg-full
    gvfs
    mission-center
  ];
}

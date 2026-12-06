{ config, pkgs, ... }:
{
  programs.yt-dlp = {
    enable = true;
    extraConfig = ''
      --js-runtimes deno
      --embed-metadata
      --embed-thumbnail
      --convert-thumbnails jpg
      --embed-chapters
      --retries 10
      --fragment-retries 10
      --extractor-retries 5
      --concurrent-fragments 4
      --cookies-from-browser brave
    '';
  };
}

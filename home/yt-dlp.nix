# Extra yt-dlp settings (merged with the ones in programs.nix): aria2c downloader,
# embedded thumbnail and English subtitles.
{ pkgs, ... }:
{
  home.packages = [ pkgs.aria2 ];

  programs.yt-dlp.settings = {
    embed-thumbnail = true;
    embed-subs = true;
    sub-langs = "en.*"; # "all" can fetch dozens of subtitle files and trigger rate limits
    downloader = "aria2c";
    downloader-args = "aria2c:'-c -x8 -s8 -k1M'";
  };
}

{ ... }:
{
  programs.imv = {
    enable = true;
    settings = {
      binds = {
        "<Escape>" = "quit";
      };
    };
  };

  # Open images with the whole folder loaded
  xdg.desktopEntries.imv-folder = {
    name = "imv (whole folder)";
    exec = "imv-dir %f";
    terminal = false;
    noDisplay = true;
    mimeType = [
      "image/png"
      "image/jpeg"
      "image/gif"
      "image/webp"
      "image/bmp"
      "image/svg+xml"
      "image/tiff"
      "image/avif"
    ];
  };


  # Default applications
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/png" = [ "imv-folder.desktop" ];
      "image/jpeg" = [ "imv-folder.desktop" ];
      "image/gif" = [ "imv-folder.desktop" ];
      "image/webp" = [ "imv-folder.desktop" ];
      "image/bmp" = [ "imv-folder.desktop" ];
      "image/svg+xml" = [ "imv-folder.desktop" ];
      "image/tiff" = [ "imv-folder.desktop" ];
      "image/avif" = [ "imv-folder.desktop" ];
      "video/mp4" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "video/webm" = [ "mpv.desktop" ];
      "video/x-msvideo" = [ "mpv.desktop" ];
    };
  };
}

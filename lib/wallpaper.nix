{ pkgs, palette }:
pkgs.runCommand "shaonishos-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
  magick -size 2560x1440 xc:'${palette.cream}' png:$out
''

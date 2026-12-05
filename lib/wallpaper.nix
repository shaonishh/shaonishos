{ pkgs, palette }:
pkgs.runCommand "shaonishos-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
  magick -size 2560x1440 gradient:'#E8E8ED-${palette.cream}' png:$out
''

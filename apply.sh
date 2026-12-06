#!/usr/bin/env bash
# Adds the new modules to your imports and switches Alacritty to nushell. Safe to run twice.
set -eu
cd "${NIXOS_DIR:-/etc/nixos}"

for m in cli-tools nushell yt-dlp; do
  grep -q "\./$m\.nix" home/default.nix || sed -i "s#^    \./neovim\.nix#&\n    ./$m.nix#" home/default.nix
done
for m in firefox-policies silent-boot; do
  grep -q "modules/nixos/$m\.nix" hosts/shaonishos/default.nix \
    || sed -i "s#^    \.\./\.\./modules/nixos/desktop\.nix#&\n    ../../modules/nixos/$m.nix#" hosts/shaonishos/default.nix
done
sed -i 's#program = "${pkgs.zsh}/bin/zsh";#program = "${pkgs.nushell}/bin/nu";#' home/alacritty.nix
echo "imports:"; grep -n -E "cli-tools|nushell|yt-dlp|firefox-policies|silent-boot" home/default.nix hosts/shaonishos/default.nix
echo "alacritty shell:"; grep -n 'program = ' home/alacritty.nix

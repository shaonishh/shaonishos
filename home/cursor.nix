{ lib, pkgs, ... }:
let
  py = pkgs.python3.withPackages (ps: [ ps.pillow ]);
  helix = pkgs.runCommand "shaonishos-helix-cursors" { nativeBuildInputs = [ py ]; } ''
    python3 ${./cursor/gen.py} "$out/share/icons/shaonishos-helix"
  '';
in
{
  home.packages = [ pkgs.adwaita-icon-theme ];
  home.pointerCursor = {
    package = lib.mkForce helix;
    name = lib.mkForce "shaonishos-helix";
    size = lib.mkForce 48;
  };
}

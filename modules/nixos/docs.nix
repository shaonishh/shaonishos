{ lib, ... }:
let
  inherit (lib.modules) mkForce;
in
{
  documentation = {
    enable = mkForce true;
    dev.enable = mkForce true;
    doc.enable = mkForce true;
    info.enable = mkForce true;
    nixos.enable = mkForce true;

    man = {
      enable = mkForce true;
      cache.enable = mkForce true;
      man-db.enable = mkForce true;
      mandoc.enable = mkForce false;
    };
  };
}

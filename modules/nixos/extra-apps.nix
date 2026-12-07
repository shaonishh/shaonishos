# Extra apps from your list. A name that does not exist in your nixpkgs is skipped
# instead of breaking the rebuild; check with `which <name>` after rebuilding.
{ lib, pkgs, ... }:
let
  pick = set: names: lib.filter (p: p != null) (map (n: set.${n} or null) names);
in
{
  environment.systemPackages =
    pick pkgs [
      "nicotine-plus"
      "prettier"
      "puddletag"
      "retroarch"
      "satisfactorymodmanager"
      "xclicker"
    ]
    ++ pick (pkgs.wineWow64Packages or { }) [ "staging" ]
    ++ pick (pkgs.kdePackages or { }) [
      "drkonqi"
      "elisa"
      "khelpcenter"
      "kwalletmanager"
      "qrca"
    ];

  services.tailscale.enable = true;
}

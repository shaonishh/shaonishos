# ADAPTED: pasted block set `nix.package` to manic-systems/manix, which would swap
# out the Nix package itself. Here manix (the Nix docs searcher in nixpkgs) is
# installed as a normal tool and nix.package is left alone.
{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.manix ];
}

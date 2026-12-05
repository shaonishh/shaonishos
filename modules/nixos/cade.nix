# ADAPTED: pasted as `tack.inputs.cade` + `modules.core`; the input now lives in flake.nix.
{ inputs, ... }:
{
  imports = [ inputs.cade.nixosModules.default ];

  programs.cade.enable = true;
}

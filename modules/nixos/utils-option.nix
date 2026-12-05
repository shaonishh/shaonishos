# ADAPTED: only the top-level `options.utils` part; the `config.modules.core`
# wrapper belongs to the other config's module system.
{ lib, ... }:
let
  utilOption = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = { };
  };
in
{
  options.utils = utilOption;
}

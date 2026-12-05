# Glue: defines the option the pasted audio / wayland-env blocks read.
# (The pasted Bluetooth block defines its own garden.* options.)
{ lib, ... }:
{
  options.garden.profiles.graphical.enable = lib.mkEnableOption "graphical profile";
}

# ADAPTED: pasted as modules.features.desktop with `constants.username`;
# your flake passes `username` via specialArgs, so that is used instead.
{ pkgs, username, ... }:
{
  environment.systemPackages = [ pkgs.ddcutil ];

  services.udev.extraRules = ''KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"'';
  users.groups.i2c = { };
  users.users.${username}.extraGroups = [ "i2c" ];

  boot.kernelModules = [ "i2c-dev" ];
}

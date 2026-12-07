{
  inputs,
  username,
  palette,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/system.nix
    ../../modules/nixos/nix.nix
    ../../modules/nixos/hardware.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/packages.nix
    ../../modules/nixos/security.nix
    ../../modules/nixos/cachix.nix
    ../../modules/nixos/intel-drivers.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/extra-apps.nix
    ../../modules/nixos/media.nix
    ../../modules/nixos/silent-boot.nix
    ../../modules/nixos/firefox.nix
    ../../modules/nixos/hyprland.nix
    ../../modules/nixos/garden-options.nix
    ../../modules/nixos/bluetooth.nix
    ../../modules/nixos/audio-graphical.nix
    ../../modules/nixos/firmware.nix
    ../../modules/nixos/wayland-env.nix
    ../../modules/nixos/docs.nix
    ../../modules/nixos/noman.nix
    ../../modules/nixos/ddcutil-i2c.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    extraSpecialArgs = {
      inherit inputs username palette;
    };
    users.${username} = import ../../home;
  };

  drivers.intel.enable = true;
  garden.system.bluetooth.enable = true;
  garden.profiles.graphical.enable = true;

  systemd.tmpfiles.rules = [
    "Z /etc/nixos - ${username} users - -"
  ];

  system.stateVersion = "26.11";
}

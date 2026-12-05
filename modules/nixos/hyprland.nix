# Hyprland as a second session next to niri. Both show up in the Noctalia greeter.
# Config: home/hyprland.nix (+ home/hypr/*.lua). Hyprland >= 0.55 reads hyprland.lua.
{ pkgs, ... }:
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # Same portal choices as niri: gtk file chooser, gnome-keyring secrets.
  xdg.portal.config.hyprland = {
    default = [
      "hyprland"
      "gtk"
    ];
    "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
    "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
  };

  # Tools used by the Hyprland keybinds (screenshots, colour picker, clipboard).
  environment.systemPackages = with pkgs; [
    grim
    satty
    hyprpicker
    pastel
    wl-clipboard
  ];
}

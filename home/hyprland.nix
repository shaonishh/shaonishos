# Hyprland (Lua config, >= 0.55): Hyprland-native dwindle tiling, numbered workspaces,
# special workspaces, faster animations, plus Noctalia as the shell (same as niri).
# The Lua modules live in home/hypr/*.lua and are linked into ~/.config/hypr/.
{
  lib,
  pkgs,
  palette,
  ...
}:
let
  modules = [
    "sn_utils"
    "sn_general"
    "sn_appearance"
    "sn_layout"
    "sn_grid"
    "sn_animations"
    "sn_windowrules"
    "sn_workspaces"
    "sn_binds"
    "sn_noctalia"
    "sn_extras"
  ];

  colorPicker = pkgs.writeShellScriptBin "sn-color-picker" ''
    sleep 0.25
    PICKED=$(${pkgs.hyprpicker}/bin/hyprpicker --radius=70 --scale=3 --autocopy --no-fancy --format=hex)
    if [ -n "$PICKED" ]; then
      alacritty --class color-picker -e ${pkgs.bash}/bin/bash -c "${pkgs.pastel}/bin/pastel color $PICKED; echo; read -n 1 -s -r -p 'Press any key to close...'"
    fi
  '';
in
{
  home.packages = [ colorPicker ];

  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hypr/hyprland.lua;

    # Border colours come from your palette (pink active, rose inactive).
    "hypr/sn_colors.lua".text = ''
      return {
        active = "rgba(FF2E88ff)",
        inactive = "rgba(${lib.removePrefix "#" palette.rose}70)",
      }
    '';
  }
  // lib.listToAttrs (
    map (n: lib.nameValuePair "hypr/${n}.lua" { source = ./hypr/${n}.lua; }) modules
  );
}

{ username, inputs, ... }:
{
  imports = [
    inputs.pjsk-cursors.homeManagerModules.default
    inputs.nixvim.homeModules.nixvim
    ./niri.nix
    ./git.nix
    ./hyprland.nix
    ./noctalia.nix
    ./programs.nix
    ./theme.nix
    ./theme-switch.nix
    ./fastfetch.nix
    ./luciole.nix
    ./speak.nix
    ./alacritty.nix
    ./activeapp.nix
    ./apps.nix
    ./neovim.nix
    ./yt-dlp.nix
    ./nushell.nix
    ./cli-tools.nix
    ./yazi.nix
    ./firefox-userchrome.nix
    ./keybind-cheatsheet.nix
    ./keys-cheatsheet.nix
    ./cursor.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";
    file."Pictures/Screenshots/.keep".text = "";
  };

  xdg = {
    enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
      setSessionVariables = true;
    };
  };
}

{
  config,
  inputs,
  pkgs,
  username,
  palette,
  ...
}:
let
  wallpaper = import ../../lib/wallpaper.nix { inherit pkgs palette; };
in
{
  imports = [
    inputs.noctalia.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
  ];

  programs.niri.enable = true;
  programs.xwayland.enable = true;
  programs.dconf.enable = true;

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      user.default = username;
      appearance = {
        scheme = "Synced";
        theme_mode = "light";
        password_style = "default";
        hide_logo = true;
        corner_radius_scale = 0.0;
        font_family = "Iosevka";
        palette = {
          primary = palette.pink;
          on_primary = palette.bg;
          secondary = palette.teal;
          on_secondary = palette.bg;
          tertiary = palette.teal;
          on_tertiary = palette.bg;
          error = palette.pink;
          on_error = palette.bg;
          surface = palette.bg;
          on_surface = palette.ink;
          surface_variant = palette.bg;
          on_surface_variant = palette.ink;
          outline = palette.ink;
          shadow = palette.ink;
          hover = palette.pink;
          on_hover = palette.bg;
        };
        wallpaper = {
          path = "${wallpaper}";
          fill_mode = "crop";
          blur = 0.0;
          tint = 0.0;
        };
      };
      clock = {
        enabled = true;
        position = "above-panel";
        time_format = "{:%H:%M}";
        date_format = "%A, %x";
        time_font_size = 64;
        date_font_size = 16;
      };
      cursor = {
        theme = "Bibata-Modern-Classic";
        size = 24;
        path = "${pkgs.bibata-cursors}/share/icons";
      };
      keyboard = {
        layout = "us";
        numlock = true;
      };
      idle.timeout = 300;
    };
  };

  security.pam.services.greetd.enableGnomeKeyring = true;
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;
  services.dbus.implementation = "broker";
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.upower.enable = true;
  services.accounts-daemon.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];


    config = {
      common.default = [ "gtk" ];
      niri = {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      };
    };
  };

  environment.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    MOZ_ENABLE_WAYLAND = "1";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    GDK_BACKEND = "wayland,x11";
  };

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    gsettings-desktop-schemas
    kdePackages.qtwayland
  ];
}

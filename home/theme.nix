{ pkgs, palette, ... }:
{
  # GTK
  gtk = {
    enable = true;
    theme = {
      name = "WhiteSur-Light-pink";
      package = pkgs.whitesur-gtk-theme.override {
        themeVariants = [ "pink" ];
        colorVariants = [ "light" ];
        opacityVariants = [ "normal" ];
      };
    };
    iconTheme = {
      name = "WhiteSur-light";
      package = pkgs.whitesur-icon-theme;
    };

    font = {
      name = "Iosevka";
      size = 12;
    };
  };

  # Desktop settings read by portals and file managers
  dconf.settings."org/gnome/desktop/interface" = {
    icon-theme = "WhiteSur-light";
    gtk-theme = "WhiteSur-Light-pink";
  };

  # Qt
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "adwaita";
  };


  pjsk-cursor = {
    enable = true;
    character = "yoisaki-kanade";
    animated = true;
    size = 32;
  };


  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
  };
  
}

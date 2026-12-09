{
  inputs,
  pkgs,
  palette,
  username,
  ...
}:
let
  gruvbox = (import ../lib/gruvbox.nix).theme;

  terminals = import ../lib/terminals.nix;
in
{
  imports = [ inputs.noctalia.homeModules.default ];

  # Palette
  xdg.configFile."noctalia/palettes/macos.json".text = builtins.toJSON {
    light = {
      mPrimary = palette.pink;
      mOnPrimary = palette.bg;
      mSecondary = palette.teal;
      mOnSecondary = palette.bg;
      mTertiary = palette.teal;
      mOnTertiary = palette.bg;
      mError = palette.pink;
      mOnError = palette.bg;
      mSurface = palette.bg;
      mOnSurface = palette.ink;
      mSurfaceVariant = palette.bg;
      mOnSurfaceVariant = palette.ink;
      mOutline = palette.ink;
      mShadow = palette.ink;
      mHover = palette.pink;
      mOnHover = palette.bg;
      terminal = terminals.pink;
    };
    dark = {
      mPrimary = palette.pinkSoft;
      mOnPrimary = "#1D1D1F";
      mSecondary = palette.roseSoft;
      mOnSecondary = "#1D1D1F";
      mTertiary = "#0A84FF";
      mOnTertiary = "#FFFFFF";
      mError = "#FF453A";
      mOnError = "#1D1D1F";
      mSurface = "#1E1E1E";
      mOnSurface = "#F5F5F7";
      mSurfaceVariant = "#2C2C2E";
      mOnSurfaceVariant = "#AEAEB2";
      mOutline = "#48484A";
      mShadow = "#000000";
      mHover = "#3A3A3C";
      mOnHover = "#F5F5F7";
      terminal = {
        background = "#1E1E1E";
        foreground = "#F5F5F7";
        cursor = "#F5F5F7";
        cursorText = "#1E1E1E";
        selectionBg = palette.pinkSoft;
        selectionFg = "#1D1D1F";
        normal = palette.ansiDark.normal;
        bright = palette.ansiDark.bright;
      };
    };
  };

  xdg.configFile."noctalia/palettes/gruvbox.json".text = builtins.toJSON {
    dark = {
      mPrimary = gruvbox.base0D;
      mOnPrimary = gruvbox.base00;
      mSecondary = gruvbox.base0C;
      mOnSecondary = gruvbox.base00;
      mTertiary = gruvbox.base0E;
      mOnTertiary = gruvbox.base00;
      mError = gruvbox.base08;
      mOnError = gruvbox.base00;
      mSurface = gruvbox.base00;
      mOnSurface = gruvbox.base06;
      mSurfaceVariant = gruvbox.base01;
      mOnSurfaceVariant = gruvbox.base04;
      mOutline = gruvbox.base03;
      mShadow = gruvbox.base00;
      mHover = gruvbox.base02;
      mOnHover = gruvbox.base06;
      terminal = terminals.gruvbox;
    };
  };

  # Folders
  home.file."Pictures/Wallpapers/.keep".text = "";

  programs.noctalia = {
    enable = true;
    systemd.enable = false;
    settings = {
      # Theme
      theme = {
        mode = "light";
        shell_mode = "follow";
        source = "custom";
        custom_palette = "macos";
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            "luciole"
            "btop"
            "cava"
          ];
          enable_community_templates = true;
          community_ids = [ "zathura" ];
        };
      };

      # System monitor
      system = {
        monitor = {
          enabled = true;
          cpu_poll_seconds = 1.0;
          memory_poll_seconds = 1.0;
          disk_poll_seconds = 5.0;
          gpu_poll_seconds = 2.0;
        };
      };

      # Plugins
      plugins = {
        enabled = [ "noctalia/wallhaven" "shaonishos/activeapp" "kenn/keybind-cheatsheet" "shaonishos/keys" ];
      };

      # Wallpapers
      wallpaper = {
        directory = "/home/${username}/Pictures/Wallpapers";
      };

      # Shell panels
      shell = {
        offline_mode = false;
        settings_window_translucent = false;

        screenshot = {
          directory = "/home/${username}/Pictures/Screenshots";
        };

        panel = {
          transparency_mode = "glass";
          borders = true;
          border_color = "outline_variant";
          border_width = 1.0;
          shadow = false;
          list_item_background = false;
        };
      };

      # Widgets
      widget = {
        osname = {
          type = "text";
          text = "shaonishOS";
        };
      
        clock = {
          type = "clock";
          format = "{:%-I:%M %p}";
        };

        active_window = {
          type = "active_window";
          display = "icon_only";
          icon_size = 18;
        };

        media = {
          album_art_only = true;
        };

        theme-switch = {
          type = "custom_button";
          glyph = "palette";
          tooltip = "Switch theme";
          actions = {
            left = "exec shaonishos-theme";
          };
        };

        cpu = {
          type = "sysmon";
          stat = "cpu_usage";
          visualization = "gauge";
          show_value = true;
          show_glyph = true;
        };
        ram = {
          type = "sysmon";
          stat = "ram_pct";
          visualization = "gauge";
          show_value = true;
          show_glyph = true;
        };
        disk = {
          type = "sysmon";
          stat = "disk_used_pct";
          path = "/";
          visualization = "gauge";
          show_value = true;
          show_glyph = true;
        };
        gpu = {
          type = "sysmon";
          stat = "gpu_usage";
          visualization = "gauge";
          show_value = true;
          show_glyph = true;
        };
      };

      # Bar
      bar = {
        default = {
          position = "top";
          thickness = 26;
          background_opacity = 1.0;
          compositor_blur = false;
          radius = 0;
          radius_top_left = 0;
          radius_top_right = 0;
          radius_bottom_left = 0;
          radius_bottom_right = 0;
          margin_ends = 0;
          margin_edge = 0;
          widget_spacing = 18;
          font_weight = 700;
          capsule = false;
          capsule_opacity = 1.0;
          start = [ "osname" "clock" "launcher" "wallpaper" "workspaces" "active_app" ];
          center = [ ];
          end = [
            "media"
            "cpu"
            "ram"
            "disk"
            "gpu"
            "tray"
            "notifications"
            "clipboard"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "keyboard_layout"
            "battery"
            "screenshot"
            "theme-switch"
            "settings"
            "control-center"
            "session"
          ];
        };
      };
    };
  };
}

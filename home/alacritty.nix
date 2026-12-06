{
  pkgs,
  config,
  lib,
  ...
}:
let
  alacrittyColors = import ../lib/alacritty-colors.nix { inherit pkgs; };
  alacrittySeed = alacrittyColors.mk "pink" (import ../lib/terminals.nix).pink;
in
{
  programs.alacritty = {
    enable = true;
    package = pkgs.alacritty;

    settings = {
      general.import = [ "${config.xdg.stateHome}/shaonishos/alacritty-colors.toml" ];

      env = {
        TERM = "xterm-256color";
      };

      window = {
        dimensions = {
          columns = 110;
          lines = 32;
        };
        padding = {
          x = 6;
          y = 6;
        };
        dynamic_padding = false;
        decorations = "none";
        opacity = 1.0;
        blur = false;
        startup_mode = "Windowed";
        title = "Alacritty";
        class = {
          instance = "Alacritty";
          general = "Alacritty";
        };
        decorations_theme_variant = "None";
      };

      scrolling = {
        history = 10000;
        multiplier = 3;
      };

      font = {
        normal = {
          family = "Iosevka";
          style = "Regular";
        };
        bold = {
          family = "Iosevka";
          style = "Bold";
        };
        italic = {
          family = "Iosevka";
          style = "Italic";
        };
        bold_italic = {
          family = "Iosevka";
          style = "Bold Italic";
        };
        size = 16.0;
        builtin_box_drawing = true;
      };

      bell = {
        animation = "EaseOutExpo";
        duration = 0;
        color = "#A81F58";
        command = "None";
      };

      selection = {
        semantic_escape_chars = ",│`|:\"' ()[]{}<>\t";
        save_to_clipboard = true;
      };

      mouse = {
        hide_when_typing = true;
      };

      cursor = {
        style = {
          shape = "Block";
          blinking = "Off";
        };
        vi_mode_style = "None";
        unfocused_hollow = true;
        blink_interval = 750;
        blink_timeout = 5;
        thickness = 0.15;
      };

      terminal = {
        shell = {
          program = "${pkgs.nushell}/bin/nu";
          args = [ "-l" ];
        };
      };

      keyboard = {
        bindings = [
          { key = "V"; mods = "Control|Shift"; action = "Paste"; }
          { key = "C"; mods = "Control|Shift"; action = "Copy"; }
          { key = "Insert"; mods = "Shift"; action = "Paste"; }
          { key = "K"; mods = "Control|Shift"; action = "ScrollLineUp"; }
          { key = "J"; mods = "Control|Shift"; action = "ScrollLineDown"; }
          { key = "PageUp"; mods = "Control|Shift"; action = "ScrollPageUp"; }
          { key = "PageDown"; mods = "Control|Shift"; action = "ScrollPageDown"; }
          { key = "Home"; mods = "Control|Shift"; action = "ScrollToTop"; }
          { key = "End"; mods = "Control|Shift"; action = "ScrollToBottom"; }
          { key = "Equals"; mods = "Control|Shift"; action = "IncreaseFontSize"; }
          { key = "Minus"; mods = "Control|Shift"; action = "DecreaseFontSize"; }
          { key = "Back"; mods = "Control|Shift"; action = "ResetFontSize"; }
          { key = "N"; mods = "Control|Shift"; action = "CreateNewWindow"; }
          { key = "Space"; mods = "Control|Shift"; mode = "~Search"; action = "SearchForward"; }
        ];
      };
    };
  };

  # Colors are copied in by shaonishos-theme; this seeds the pink set before the first switch
  home.activation.seedAlacrittyColors = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dir="${config.xdg.stateHome}/shaonishos"
    file="$dir/alacritty-colors.toml"
    run mkdir -p "$dir"
    if [ ! -e "$file" ]; then
      run cp ${alacrittySeed} "$file"
      run chmod u+w "$file"
    fi
  '';

  # Optional background-image config for Alacritty
  xdg.configFile."alacritty/alacritty-bg.toml".text = ''
    [general]
    import = [ "${config.xdg.configHome}/alacritty/alacritty.toml" ]

    [window]
    opacity = 1.0
  '';

  xdg.dataFile."applications/alacritty-bg.desktop".text = ''
    [Desktop Entry]
    Version=1.0
    Type=Application
    Name=Alacritty with Background
    Comment=Terminal emulator with random background image
    Exec=alacritty-bg
    Icon=utilities-terminal
    Terminal=false
    Categories=System;TerminalEmulator;Utility;
    Keywords=terminal;shell;prompt;
  '';

  # alacritty-bg: pick a random wallpaper, update symlink, launch alacritty.
  home.packages = [
    (pkgs.writeShellScriptBin "alacritty-bg" ''
      set -euo pipefail

      SOURCE_DIR="$HOME/Pictures/Wallpapers"
      LINK_PATH="$HOME/Pictures/current_image_alacritty"
      CONFIG_FILE="$HOME/.config/alacritty/alacritty-bg.toml"
      LAUNCH=1
      FOREGROUND=0

      usage() {
        echo "Usage: alacritty-bg [options] [--] [alacritty_args...]"
        echo "  -s, --source DIR   image folder (default: ~/Pictures/Wallpapers)"
        echo "  -l, --link PATH    symlink path (default: ~/Pictures/current_image_alacritty)"
        echo "      --no-launch    only update the symlink"
        echo "      --foreground   run alacritty in the foreground"
        echo "  -h, --help         show this help"
      }

      while [[ $# -gt 0 ]]; do
        case "$1" in
          -s|--source)
            [[ $# -ge 2 ]] || { echo "Missing value for $1" >&2; exit 2; }
            SOURCE_DIR="$2"; shift 2;;
          -l|--link)
            [[ $# -ge 2 ]] || { echo "Missing value for $1" >&2; exit 2; }
            LINK_PATH="$2"; shift 2;;
          --no-launch) LAUNCH=0; shift;;
          --foreground) FOREGROUND=1; shift;;
          -h|--help) usage; exit 0;;
          --) shift; break;;
          -*) echo "Unknown option: $1" >&2; exit 2;;
          *) break;;
        esac
      done

      if [[ ! -d "$SOURCE_DIR" ]]; then
        echo "Source directory not found: $SOURCE_DIR" >&2
        exit 1
      fi

      CHOSEN="$(${pkgs.findutils}/bin/find -L "$SOURCE_DIR" -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.bmp' -o -iname '*.gif' \) \
        -print0 | ${pkgs.coreutils}/bin/shuf -z -n 1 | ${pkgs.coreutils}/bin/tr -d '\0')"
      if [[ -z "$CHOSEN" ]]; then
        echo "No images found in: $SOURCE_DIR" >&2
        exit 1
      fi

      mkdir -p "$(dirname "$LINK_PATH")"
      ln -sfn "$CHOSEN" "$LINK_PATH"

      if (( LAUNCH )); then
        if (( FOREGROUND )); then
          exec ${pkgs.alacritty}/bin/alacritty --config-file "$CONFIG_FILE" "$@"
        else
          ${pkgs.util-linux}/bin/setsid -f ${pkgs.alacritty}/bin/alacritty --config-file "$CONFIG_FILE" "$@" >/dev/null 2>&1 < /dev/null
        fi
      fi
    '')
  ];
}

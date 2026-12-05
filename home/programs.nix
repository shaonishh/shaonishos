{ config, lib, pkgs, palette, ... }:

let
  # --- mpv helpers ---
  shaders_dir = "${pkgs.mpv-shim-default-shaders}/share/mpv-shim-default-shaders/shaders";

  shaderList =
    shaders:
    lib.concatMapStringsSep ":"
      (s: if (lib.hasSuffix ".hook" s) then "${shaders_dir}/${s}" else "${shaders_dir}/${s}.glsl")
      (
        [
          "noise_static_luma.hook"
          "noise_static_chroma.hook"
        ]
        ++ shaders
      );

  anime4k_shaders = map (s: "Anime4K_" + s) [
    "Clamp_Highlights"
    "Restore_CNN_VL"
    "Upscale_CNN_x2_VL"
    "AutoDownscalePre_x2"
    "AutoDownscalePre_x4"
    "Upscale_CNN_x2_M"
  ];

  createShaderKeybind =
    shaders: description:
    ''no-osd change-list glsl-shaders set "${shaderList shaders}"; show-text "${description}"'';

  shaderKeybinds = lib.listToAttrs (
    lib.imap
      (i: v: {
        name = "CTRL+${toString i}";
        value = v;
      })
      [
        (createShaderKeybind anime4k_shaders "Anime4K: Mode A (HQ)")
        (createShaderKeybind [ "NVScaler" ] "NVScaler x2")
        (createShaderKeybind [ "FSR" ] "AMD FidelityFX Super Resolution")
        (createShaderKeybind [ "CAS-scaled" ] "AMD FidelityFX Contrast Adaptive Sharpening")
        (createShaderKeybind [ "FSRCNNX_x2_16-0-4-1" ] "FSRCNNX High")
        (createShaderKeybind [ "FSRCNNX_x2_8-0-4-1" ] "FSRCNNX")
        (createShaderKeybind [ "nnedi3-nns256-win8x6.hook" ] "NNEDI3")
      ]
  );

  smartskipCategories = lib.concatStringsSep "; " (
    lib.mapAttrsToList (k: v: "${k}>${v}") {
      prologue = "Prologue/^Intro";
      opening = "^OP / OP$/^Opening";
      ending = "^ED / ED$/^Ending";
      preview = "Preview$";
      credit = "^Credit";
      sponsorblock = "Sponsor/SponsorBlock";
    }
  );

  # --- starship helpers ---
     accent_bg = palette.pink;
  accent_dark = palette.rose;
  important_style = "bg:${palette.cream} fg:bold ${palette.rose}";

  # --- yt-dlp helpers ---
  mkFormat =
    height: ''"bestvideo[height<=?${toString height}][ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best"'';

  # --- eza resolved-symlink tree script ---
  etree = pkgs.writeShellApplication {
    name = "etree";
    runtimeInputs = [ pkgs.eza ];
    text = /* sh */ ''
      # Get all arguments except the last one
      args=("''${@:1:$#-1}")

      # Get the last argument
      last_arg="''${!#}"

      if [ -L "$last_arg" ]; then
          set -- "''${args[@]}" "$(readlink -f "$last_arg")"
      else
          # If it's not a symlink, keep the original arguments
          set -- "$@"
      fi

      # run eza with resolved arguments
      eza -la --git-ignore --tree --hyperlink --level 5 "$@"
    '';
  };
in
{
  home.packages = [ etree ];

  home.shellAliases = {
    # yt-dlp aliases
    yt = "yt-dlp";
    yt1080 = ''yt-dlp --format ${mkFormat 1080}'';
    ytaudio = "yt-dlp --audio-format mp3 --extract-audio";
    ytsubonly = "yt-dlp --no-download-archive --skip-download --write-subs";
    ytplaylist = "yt-dlp --output '%(playlist_index)d - %(title)s.%(ext)s'";

    # eza + tree aliases
    cls = "command ls";
    ls = "eza --icons --group-directories-first --header --octal-permissions --no-permissions --hyperlink -la";
    ll = "eza --icons --group-directories-first --header --octal-permissions --no-permissions --hyperlink -l";
    la = "eza --icons --group-directories-first --header --octal-permissions --no-permissions --hyperlink -a";
    lt = "eza --icons --group-directories-first --header --octal-permissions --no-permissions --hyperlink --tree";
    lla = "eza --icons --group-directories-first --header --octal-permissions --no-permissions --hyperlink -la";
    t = "tree";

    rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#shaonishos";
  };



  home.sessionVariables.EZA_COLORS = lib.concatStringsSep ":" [
    "di=38;2;232;165;190"  # directories -> pink
    "ex=38;2;217;143;163"  # executables -> rose
    "ln=38;2;217;143;163"  # symlink name -> rose
    "lp=38;2;110;110;115"  # symlink target path -> muted gray
    "or=38;2;255;59;48"    # broken symlink -> red
    "bo=38;2;255;59;48"    # broken symlink -> red
    "fi=38;2;29;29;31"     # regular files -> dark text
    "da=38;2;110;110;115"  # dates -> muted gray

    # file sizes: both the shorthand AND every explicit magnitude, to be safe
    "sn=38;2;232;165;190"
    "sb=38;2;110;110;115"
    "nb=38;2;232;165;190" "nk=38;2;232;165;190" "nm=38;2;232;165;190" "ng=38;2;232;165;190" "nh=38;2;232;165;190"
    "ub=38;2;110;110;115" "uk=38;2;110;110;115" "um=38;2;110;110;115" "ug=38;2;110;110;115" "uh=38;2;110;110;115"

    # owner / group
    "uu=38;2;217;143;163"  # you
    "un=38;2;110;110;115"  # someone else
    "uR=38;2;255;59;48"    # root
    "gu=38;2;110;110;115"
    "gn=38;2;110;110;115"

    # permission bits
    "ur=38;2;217;143;163" "uw=38;2;217;143;163" "ux=38;2;217;143;163" "ue=38;2;217;143;163"
    "gr=38;2;110;110;115" "gw=38;2;110;110;115" "gx=38;2;110;110;115"
    "tr=38;2;110;110;115" "tw=38;2;110;110;115" "tx=38;2;110;110;115"

    "xx=38;2;110;110;115"  # punctuation/dashes
  ];

  
    programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    enableCompletion = true;
    history.size = 10000;
  };

  programs.zoxide.enable = true;

  programs.fzf.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.newsboat = {
    enable = true;
    autoReload = true;
    urls = [
      {
        url = "https://feeds.npr.org/1001/rss.xml";
        tags = [ "npr" ];
      }
      {
        url = "https://feeds.npr.org/1004/rss.xml";
        tags = [ "npr" ];
      }
      {
        url = "https://www.pbs.org/newshour/feeds/rss/headlines";
        tags = [ "pbs" ];
      }
      {
        url = "https://learningenglish.voanews.com/api/zbmroml-vomx-tpeqboo_";
        tags = [ "voa" ];
      }
    ];
  };

       programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = false;
      format = lib.concatStrings [
        "$username"
        "$hostname"
        "$directory "
        "$git_branch"
        "$git_state"
        "$git_status"
        "$nix_shell"
        " "
        "$character"
      ];
            character = {
        error_symbol = "[ ](bold ${palette.error})";
        success_symbol = "[](${accent_bg})";
        vimcmd_symbol = "[](${accent_dark})";
      };

      username = {
        style_root = important_style;
        style_user = important_style;
        format = "[ $user ]($style) in ";
      };
      hostname = {
        style = important_style;
      };
      directory = {
        format = "[ $path ]($style)";
        style = "bold bg:${accent_bg} fg:${palette.text}";
      };
      git_branch = {
        symbol = "";
        format = "on [$symbol $branch]($style)";
        style = "${palette.rose}";
      };
      git_state = {
        format = "([$state( $progress_current/$progress_total)]($style)) ";
        style = "bright-black";
      };
      git_status = {
        conflicted = "​";
        deleted = "​";
        format = "[[(*$conflicted$untracked$modified$staged$renamed$deleted)](218) ($ahead_behind$stashed)]($style) ";
        modified = "​";
        renamed = "​";
        staged = "​";
        stashed = "≡";
        style = "${accent_dark}";
        untracked = "​";
      };
      nix_shell = {
        format = "[$symbol]($style) ";
        symbol = "";
        style = "bold ${accent_bg}";
      };
    };
  };


  programs.yt-dlp = {
    enable = true;
    settings = {
      add-metadata = true;
      format = mkFormat 720;
      no-mtime = true;
      output = "%(title)s (%(channel)s).%(ext)s";
      sponsorblock-mark = "all";
      windows-filenames = true;
      extractor-args = "youtube:player_client=default,-android_sdkless";
    };
  };

  programs.eza = {
    enable = true;
    enableFishIntegration = false;
    icons = "auto";
    git = false;
    extraOptions = [
      "--group-directories-first"
      "--header"
      "--octal-permissions"
      "--no-permissions"
      "--hyperlink"
    ];
  };






  programs.cava = {
    enable = true;
    settings = {
      general = {
        mode = "normal";
        framerate = 60;
        bars = 0;
        bar_width = 4;
        bar_spacing = 1;
      };
      input = {
        method = "pulse";
        source = "auto";
      };
      smoothing = { };
      eq = { };
      color = {
        theme = "noctalia";
      };
    };
  };

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "noctalia";
      theme_background = false;
      cpu_single_graph = true;
      show_gpu_info = "Off";
      show_disks = true;
      show_swap = true;
      swap_disk = false;
      use_fstab = false;
      only_physical = false;
      zfs_arc_cached = true;
      shown_boxes = "cpu mem net proc gpu0";
      gpu_mirror_graph = false;
      disks_filter = "/ /boot /persist";
    };
  };

  programs.zathura = {
    enable = true;
    mappings = {
      "D" = "toggle_page_mode";
      "J" = "zoom out";
      "K" = "zoom in";
      "R" = "rotate";
      "d" = "scroll half-down";
      "i" = "recolor";
      "p" = "print";
      "r" = "reload";
      "u" = "scroll half-up";
    };
    options = {
      adjust-open = "best-fit";
      recolor = true;
      statusbar-h-padding = 0;
      statusbar-v-padding = 0;
    };
    extraConfig = ''
      include "${config.xdg.configHome}/zathura/noctaliarc"
    '';
  };

  programs.mpv = {
    enable = true;

    scripts = with pkgs.mpvScripts; [
      dynamic-crop
      mpris
      seekTo
      modernz
      thumbfast
      smartskip
      sponsorblock
    ];

    bindings = {
      MBTN_LEFT = "cycle pause";
      WHEEL_UP = "ignore";
      WHEEL_DOWN = "ignore";
      RIGHT = "no-osd seek 10";
      LEFT = "no-osd seek -10";
      UP = "no-osd seek -60";
      DOWN = "no-osd seek 60";
      i = "script-binding stats/display-stats-toggle";
      l = "no-osd seek 10";
      h = "no-osd seek -10";
      j = "no-osd seek -60";
      k = "no-osd seek 60";
      S = "cycle sub";
      "[" = "add speed -0.1";
      "]" = "add speed 0.1";
      I = ''cycle-values vf "sub,lavfi=negate" ""'';

      # disable annoying defaults
      "1" = "ignore";
      "2" = "ignore";
      "3" = "ignore";
      "4" = "ignore";
      "5" = "ignore";
      "6" = "ignore";
      "7" = "ignore";
      "8" = "ignore";
      "9" = "ignore";
      "0" = "ignore";
      "/" = "ignore";
      "*" = "ignore";
      "Alt+left" = "ignore";
      "Alt+right" = "ignore";
      "Alt+up" = "ignore";
      "Alt+down" = "ignore";

      # clear all shaders
      "CTRL+0" = ''no-osd change-list glsl-shaders clr ""; show-text "Shaders cleared"'';
    }
    // shaderKeybinds;

    config = {
      profile = "gpu-hq";
      input-ipc-server = "/tmp/mpvsocket";
      save-position-on-quit = true;
      force-seekable = true;
      cursor-autohide = 100;
      window-dragging = false;

      vo = "gpu-next";
      gpu-api = "vulkan";
      hwdec-codecs = "all";

      demuxer-mkv-subtitle-preroll = true;

      deband = true;
      deband-grain = 0;
      deband-range = 12;
      deband-threshold = 32;

      dither-depth = "auto";
      dither = "fruit";

      sub-auto = "fuzzy";
      sub-pos = 100;
      sub-gauss = "1.0";
      sub-gray = true;
      sub-use-margins = false;
      sub-font-size = 45;
      sub-scale-by-window = true;
      sub-scale-with-window = false;

      screenshot-directory = "~/Pictures/Screenshots";

      slang = "en,eng,english";
      alang = "jp,jpn,japanese,en,eng,english";

      write-filename-in-watch-later-config = true;

      # modernz overrides
      osc = false;
      border = false;
    };

    profiles = {
      anime = {
        profile-desc = "Anime";
        profile-cond = "path:find('Anime/')";
        glsl-shaders = shaderList anime4k_shaders;
        dscale = "mitchell";
        cscale = "spline64";
      };
    };

    scriptOpts = {
      modernz = {
        chapter_skip_buttons = true;
        fullscreen_button = false;
        greenandgrumpy = true;
        hidetimeout = 1000;
        hover_effect_color = "#7F7F7F";
        icon_theme = "material";
        icon_style = "outline";
        info_button = false;
        jump_buttons = false;
        loop_button = false;
        nibble_color = "#7F7F7F";
        nibbles_style = "bar";
        ontop_button = false;
        osc_on_seek = false;
        osc_on_start = false;
        playlist_button = false;
        screenshot_button = false;
        seekbar_height = "small";
        seek_handle_color = "#FFFFFF";
        seek_handle_border_color = "#FFFFFF";
        seekbarbg_color = "#7F7F7F";
        seekbarfg_color = "#FFFFFF";
        speed_button = true;
        sub_margins = false;
        track_nextprev_buttons = false;
        volume_control = false;
        window_top_bar = false;
      };

      SmartSkip = {
        add_chapter_on_skip = false;
        smart_next_keybind = ''[ "PGUP" ]'';
        smart_prev_keybind = ''[ "PGDWN" ]'';
        autoload_playlist = false;
        max_skip_duration = 300;
        categories = ''[ ["internal-chapters", "${smartskipCategories}"] ]'';
        skip = ''[ ["internal-chapters", "toggle;toggle_idx;opening;ending;preview;credit;sponsorblock"], ["external-chapters", "toggle;toggle_idx"] ]'';
        skip_once = true;
        autoskip_countdown = 0;
        last_chapter_skip_behavior = ''[ ["no-chapters", "silence-skip"], ["internal-chapters", "silence-skip"], ["external-chapters", "silence-skip"] ]'';
      };
    };
  };

  xdg.configFile."mpv/script-opts/sub-select.json".text = builtins.toJSON [
    {
      alang = "jpn";
      slang = [
        "en"
        "eng"
      ];
      blacklist = [
        "signs"
        "songs"
        "translation only"
        "forced"
      ];
    }
    {
      alang = [
        "eng"
        "en"
        "unk"
        "unknown"
      ];
      slang = [
        "eng"
        "en"
        "unk"
        "unknown"
      ];
    }
    {
      alang = "*";
      slang = "eng";
    }
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/pdf" = [ "org.pwmt.zathura.desktop" ];
    };
  };
}

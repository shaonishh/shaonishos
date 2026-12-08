1.



{
  styx,
  inputs,
  lib,
  niri-lib,
  den,
  ...
}:
{
  styx.wayland._.niri =
    { host, user }:
    den.lib.parametric.fixedTo { inherit host; } {
      includes = [
        styx.wayland._.base
        styx.apps._.vicinae
      ];
      nixos =
        { config, pkgs, ... }:
        {
          imports = [ inputs.dank-material-shell.nixosModules.greeter ];
          environment = {
            # fixes zap proxy
            # making gui apps with java should be banned.
            variables.AWT_TOOLKIT = "MToolkit";
            variables._JAVA_AWT_WM_NONREPARENTING = 1;
            systemPackages = with pkgs; [
              xwayland-satellite
              file-roller
              nautilus
              satty
              celluloid
              loupe
              dsearch
              pwvucontrol
              bazaar
            ];
          };
          programs = {
            niri.enable = true;
            niri.package = pkgs.niri;
            dank-material-shell.greeter = {
              enable = true;
              configHome = "/home/quasi";
              compositor.name = "niri";
              compositor.customConfig = inputs.niri.lib.kdl.serialize.nodes (
                builtins.filter (
                  n:
                  lib.elem n.name [
                    "hotkey-overlay"
                    "input"
                    "output"
                  ]
                ) config.home-manager.users.quasi.programs.niri.config
              );
            };
            kdeconnect = {
              enable = true;
              package = pkgs.valent;
            };
          };
          services = {
            accounts-daemon.enable = true;
            greetd.settings.default_session.user = "quasi";
            gvfs.enable = true;
            geoclue2 = {
              enable = true;
              enableDemoAgent = true;
            };
          };
        };
      homeManager =
        {
          pkgs,
          config,
          ...
        }:
        {
          imports = [
            inputs.niri.homeModules.config
            inputs.dank-material-shell.homeModules.dank-material-shell
          ];
          services.swww.enable = true;
          systemd.user.services.swww.Service.ExecStartPost = lib.mapAttrsToList (
            name: display: "${lib.getExe pkgs.swww} img -o ${name} ${display.wallpaper}"
          ) host.displays;
          programs.dank-material-shell = {
            enable = true;
            systemd.enable = true;
          };
          dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
          xdg = {
            autostart.enable = true;
            configFile."gtk-4.0/gtk.css".enable = lib.mkForce false;
          };
          gtk.theme = {
            package = pkgs.colloid-gtk-theme;
            name = "Colloid";
          };
          programs.niri.settings = {
            input = {
              mouse.accel-profile = "flat";
              warp-mouse-to-focus.enable = true;
              focus-follows-mouse = {
                enable = true;
                max-scroll-amount = "0%";
              };
              touchpad = {
                tap = true;
                dwt = true;
                drag = true;
                click-method = "clickfinger";
                scroll-method = "two-finger";
              };
            };

            outputs = lib.mapAttrs (
              _: v: with v; {
                mode = { inherit width height refresh; };
                scale = scaling;
                position = { inherit x y; };
                variable-refresh-rate = vrr;
                focus-at-startup = lib.mkIf primary true;
              }
            ) host.displays;

            cursor.theme = config.home.pointerCursor.name;

            prefer-no-csd = true;

            hotkey-overlay = {
              hide-not-bound = true;
              skip-at-startup = true;
            };

            clipboard.disable-primary = true;

            layout = {
              border = {
                enable = false;
                width = 1;
              };
              focus-ring.enable = true;
              shadow.enable = true;
              gaps = 8;
              default-column-width.proportion = 0.66667;
              tab-indicator.place-within-column = true;
            };

            window-rules = [
              {
                geometry-corner-radius = {
                  top-left = 8.0;
                  top-right = 8.0;
                  bottom-left = 8.0;
                  bottom-right = 8.0;
                };
                clip-to-geometry = true;
              }
            ];

            binds =
              let
                dms = cmd: { spawn-sh = "dms ipc " + cmd; };
              in
              lib.attrsets.mergeAttrsList [
                {
                  "Mod+Q".action.close-window = [ ];

                  "Mod+Space".action = dms "spotlight toggle";
                  "Mod+Shift+Space".action.spawn-sh = "systemctl --user restart vicinae.service";

                  "Mod+Return".action.spawn = "wezterm";
                  "Mod+B".action.spawn = "zen-beta";

                  "Mod+Shift+E".action.spawn = toString (
                    pkgs.writeScript "open-emacs" ("#!${lib.getExe pkgs.nushell}" + builtins.readFile ./emacs.nu)
                  );

                  "Mod+W".action.toggle-overview = [ ];
                  "Mod+O".action.show-hotkey-overlay = [ ];

                  "Mod+Escape".action = dms "lock lock";

                  "Mod+V".action = dms "clipboard toggle";

                  "Mod+Shift+S".action.screenshot = [ ];
                  "Mod+S".action.screenshot-window = [ ];
                  "Mod+Ctrl+S".action.spawn-sh = "niri msg action screenshot-screen && wl-paste | satty -f -";

                  # "Mod+Insert".action = set-dynamic-cast-window;
                  # "Mod+Shift+Insert".action = set-dynamic-cast-monitor;
                  # "Mod+Delete".action = clear-dynamic-cast-target;

                  XF86AudioRaiseVolume = {
                    allow-when-locked = true;
                    action = dms "audio increment 3";
                  };
                  XF86AudioLowerVolume = {
                    allow-when-locked = true;
                    action = dms "audio decrement 3";
                  };
                  XF86AudioMute = {
                    allow-when-locked = true;
                    action = dms "audio mute";
                  };
                  XF86AudioMicMute = {
                    allow-when-locked = true;
                    action = dms "audio micmute";
                  };

                  XF86AudioPlay = {
                    allow-when-locked = true;
                    action = dms "mpris playPause";
                  };
                  XF86AudioNext = {
                    allow-when-locked = true;
                    action = dms "mpris next";
                  };
                  XF86AudioPrev = {
                    allow-when-locked = true;
                    action = dms "mpris prev";
                  };

                  XF86MonBrightnessUp.action = dms "brightness increment 5";
                  XF86MonBrightnessDown.action = dms "brightness decrement 5";

                  "Mod+Shift+T".action.toggle-column-tabbed-display = [ ];

                  # "Mod+Tab".action = focus-window-down-or-column-right;
                  # "Mod+Shift+Tab".action = focus-window-up-or-column-left;

                  "Mod+G".action.switch-focus-between-floating-and-tiling = [ ];

                  "Mod+H".action.focus-column-or-monitor-left = [ ];
                  "Mod+J".action.focus-window-or-workspace-down = [ ];
                  "Mod+K".action.focus-window-or-workspace-up = [ ];
                  "Mod+L".action.focus-column-or-monitor-right = [ ];

                  "Mod+Shift+H".action.move-column-left-or-to-monitor-left = [ ];
                  "Mod+Shift+J".action.move-window-down = [ ];
                  "Mod+Shift+K".action.move-window-up = [ ];
                  "Mod+Shift+L".action.move-column-right-or-to-monitor-right = [ ];

                  "Mod+WheelScrollDown".action.focus-column-right = [ ];
                  "Mod+WheelScrollUp".action.focus-column-left = [ ];
                }
                (niri-lib.binds {
                  suffixes."H" = "monitor-left";
                  suffixes."J" = "monitor-down";
                  suffixes."K" = "monitor-up";
                  suffixes."L" = "monitor-right";
                  prefixes."Mod+Ctrl" = "focus";
                  prefixes."Mod+Ctrl+Shift" = "move-column-to";
                })
                (niri-lib.binds {
                  suffixes."Home" = "first";
                  suffixes."End" = "last";
                  prefixes."Mod" = "focus-column";
                  prefixes."Mod+Ctrl" = "move-column-to";
                })
                (niri-lib.binds {
                  suffixes = builtins.listToAttrs (
                    map (n: {
                      name = toString n;
                      value = [
                        "workspace"
                        n
                      ];
                    }) (lib.range 1 9)
                  );
                  prefixes."Mod" = "focus";
                  prefixes."Mod+Shift" = "move-column-to";
                })
                {
                  "Mod+Comma".action.consume-window-into-column = [ ];
                  "Mod+Period".action.expel-window-from-column = [ ];

                  "Mod+R".action.switch-preset-column-width = [ ];
                  "Mod+E".action.switch-preset-column-width-back = [ ];
                  "Mod+F".action.maximize-column = [ ];
                  "Mod+Shift+F".action.fullscreen-window = [ ];
                  "Mod+C".action.center-column = [ ];
                  "Mod+T".action.toggle-window-floating = [ ];

                  "Mod+Shift+Escape".action.toggle-keyboard-shortcuts-inhibit = [ ];
                  "Mod+Shift+Ctrl+T".action.toggle-debug-tint = [ ];
                  "Ctrl+Alt+Delete".action.quit = [ ];
                }
              ];
          };
        };
    };
}















2. 




{ inputs, ... }:
let
  sops_config = {
    defaultSopsFile = ./secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/var/lib/secrets/sops/age/keys.txt";
  };
in
{
  styx.secrets = {
    homeManager =
      { pkgs, ... }:
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];
        sops = sops_config;
        home.sessionVariables.SOPS_AGE_KEY_FILE = sops_config.age.keyFile;
        home.packages = [ pkgs.sops ];
      };
    nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];
      sops = sops_config;
    };
  };
}







3.





{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.mikoshi.backups;
in
{
  options.mikoshi.backups = {
    secretFile = lib.options.mkOption {
      type = lib.types.path;
      description = "path to sops file with credentials";
      default = config.sops.defaultSopsFile;
    };
    remotePath = lib.options.mkOption {
      type = lib.types.str;
      description = "path on remote to borg repository";
      default = "/home/borg";
    };
    remote = lib.options.mkOption {
      type = lib.types.enum [
        "storage-box"
        "carbon" # TODO: configure users and stuff
      ];
      description = "remote for backups";
      default = "storage-box";
    };
    configurations = lib.options.mkOption {
      type = lib.types.attrs;
      description = "configurations for services.borgmatic.configurations";
      default = { };
    };
    zfsCompat = lib.mkEnableOption "zfs compat permissions";
  };

  config = lib.mkIf (builtins.length (builtins.attrNames cfg.configurations) > 0) {
    # we always want a local copy of borg for inspection
    environment.systemPackages = [ pkgs.borgbackup ];

    # define secrets based on remote
    sops = {
      secrets =
        lib.genAttrs
          [
            "backups/${cfg.remote}/user" # sub-user for access to the storage box
            "backups/${cfg.remote}/port" # port for ssh to storage box
            "backups/${cfg.remote}/host" # hostname of storage box
            "backups/${cfg.remote}/key" # ssh private key to access storage box
            "backups/${cfg.remote}/host_key" # ssh host key of storage box
            "backups/${cfg.remote}/encryption_passphrase" # encryption key for borg repo
          ]
          (_: {
            sopsFile = cfg.secretFile;
          });
      # borgmatic shared configuration to provide repositories for per-application backups
      templates.borgmaticCredentials.content = ''
        storagePort=${config.sops.placeholder."backups/${cfg.remote}/port"}
        storageUser=${config.sops.placeholder."backups/${cfg.remote}/user"}
        storageHost=${config.sops.placeholder."backups/${cfg.remote}/host"}
        borgKey=${config.sops.placeholder."backups/${cfg.remote}/encryption_passphrase"}
      '';
    };

    # passthrough secrets via env
    systemd.services.borgmatic = {
      serviceConfig = {
        EnvironmentFile = config.sops.templates.borgmaticCredentials.path;
        User = "root";
        Group = "root";
      }
      # optionally, lower some restrictions to enable ZFS hooks
      // (lib.optionalAttrs cfg.zfsCompat {
        PrivateDevices = "no";
        CapabilityBoundingSet = lib.mkForce "CAP_DAC_READ_SEARCH CAP_NET_RAW CAP_SETUID CAP_SETGID CAP_SYS_ADMIN";
        SystemCallFilter = "@mount";
        NoNewPrivileges = lib.mkForce false;
      });

      # ensure the path contains all required stuff, including some optionals like systemd and podman
      path = [
        config.systemd.package # for systemctl
        pkgs.borgmatic # borgmatic itself, for good measure
      ]
      ++ (lib.optionals cfg.zfsCompat [
        pkgs.zfs
        pkgs.util-linux
      ])
      ++ (lib.optional config.virtualisation.podman.enable pkgs.podman)
      ++ (lib.optional config.services.postgresql.enable config.services.postgresql.package);
    };

    systemd.services.borgmatic-postgres-password-setup =
      lib.mkIf (config.mikoshi.postgresql.enable or false)
        {
          before = [ "borgmatic.service" ];
          wantedBy = [ "multi-user.target" ];

          path = [ config.services.postgresql.finalPackage ];

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            User = "postgres";
          };

          script = ''
            psql -c "alter user postgres with password 'borgmatic';"
          '';
        };

    services.borgmatic = {
      enable = true;
      # NOTE: we cannot use this, because out env variables are bound to sops
      enableConfigCheck = false;

      settings.relocated_repo_access_is_ok = true;

      # extend configurations with settings for remote
      configurations = builtins.mapAttrs (
        name: backupConfig:
        lib.recursiveUpdate
          {
            repositories = [
              {
                label = cfg.remote;
                path =
                  if cfg.remote == "storage-box" then
                    "ssh://\${storageUser}@\${storageHost}:\${storagePort}${cfg.remotePath}"
                  else
                    "/hard-media/backup/borg/";
              }
            ];

            # defaults, usually overriden by backupConfig
            archive_name_format = "{hostname}-${name}-{now}";
            source_directories = [ ];

            # Passphrase to unlock the encryption key with.
            encryption_passphrase = "\${borgKey}";
            # Number of seconds between each checkpoint during a long-running backup.
            checkpoint_interval = 1800;
            # Type of compression to use when creating archives.
            compression = "zlib,6";
            # repo access may be done locally
            relocated_repo_access_is_ok = true;

            # Command to use instead of "ssh". This can be used to specify ssh options.
            ssh_command = "ssh -p \${storagePort} -i ${
              config.sops.secrets."backups/${cfg.remote}/key".path
            } -o UserKnownHostsFile=${config.sops.secrets."backups/${cfg.remote}/host_key".path}";

            # Keep all archives within this time interval. See "skip_actions" for
            # disabling pruning altogether.
            # Number of daily archives to keep.
            keep_daily = 1;
            # Number of weekly archives to keep.
            keep_weekly = 1;
            # Number of monthly archives to keep.
            keep_monthly = 6;
            # Number of yearly archives to keep.
            keep_yearly = 0;

            checks = [
              {
                name = "repository";
                frequency = "1 month";
              }
              {
                name = "archives";
                frequency = "1 month";
              }
              {
                name = "data";
                frequency = "2 month";
              }
            ];
          }
          # NOTE: backupConfig must be second to enable overrides of the defaults above
          backupConfig
      ) cfg.configurations;
    };
  };
}










4.







{
    unify.home =
        {
            lib,
            config,
            ...
        }:
        {
            programs.firefox.enable = true;

            xdg.mimeApps = {
                defaultApplicationPackages = [ config.programs.firefox.finalPackage ];

                associations.added = lib.attrsets.genAttrs [
                    "application/json"
                    "text/html"
                    "text/xhtml"
                    "x-scheme-handler/mailto"
                ] (_: "firefox.desktop");
            };

            home = {
                # xdg-ninja-ness
                file.".mozilla/native-messaging-hosts".enable = lib.mkForce false;
                sessionVariables.BROWSER = "firefox";
            };
        };
}

















5.




{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  betterfox = pkgs.fetchFromGitHub {
    owner = "yokoffing";
    repo = "Betterfox";
    rev = "128.0";
    hash = "sha256-Xbe9gHO8Kf9C+QnWhZr21kl42rXUQzqSDIn99thO1kE=";
  };
in
{
  imports = [
    ./users.nix
  ];

  options = {
    funkouna = {
      browser = {
        firefox = {
          enable = mkEnableOption "firefox";
        };
      };
    };
  };

  config = mkIf config.funkouna.browser.firefox.enable {
    programs = {
      firefox = {
        enable = true;
        package = pkgs.firefox.overrideAttrs (old: {
          buildCommand =
            old.buildCommand
            + ''
              substituteInPlace $out/bin/firefox \
                --replace "exec -a" ${lib.escapeShellArg "MOZ_WEBRENDER=1 MOZ_USE_XINPUT2=1"}" exec -a"
            '';
        });
        profiles = {
          default = {
            id = 0;
            isDefault = true;
            extraConfig = ''
              ${lib.replaceStrings [ "); [" ] [ "); // [" ] (lib.readFile "${betterfox}/Securefox.js")}
              ${lib.replaceStrings [ "); [" ] [ "); // [" ] (lib.readFile "${betterfox}/Fastfox.js")}
              ${lib.replaceStrings [ "); [" ] [ "); // [" ] (lib.readFile "${betterfox}/Peskyfox.js")}
            '';
            settings = {
              "browser.tabs.loadInBackground" = true;
              "widget.gtk.rounded-bottom-corners.enabled" = false;
              "gnomeTheme.hideSingleTab" = true;
              "gnomeTheme.bookmarksToolbarUnderTabs" = true;
              "gnomeTheme.normalWidthTabs" = false;
              "gnomeTheme.tabsAsHeaderbar" = false;
              "browser.fullscreen.autohide" = false;
              "intl.accept_languages" = "en-US,en";
              "browser.startup.page" = 3;
              "browser.aboutConfig.showWarning" = false;
              "browser.ctrlTab.sortByRecentlyUsed" = false;
              "browser.download.useDownloadDir" = false;
              "browser.translations.neverTranslateLanguages" = "de";
              "privacy.clearOnShutdown.history" = false;
              "devtools.chrome.enabled" = true;
              "browser.tabs.crashReporting.sendReport" = false;
              "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
              "svg.context-properties.content.enabled" = false;
              "browser.newtabpage.activity-stream.newtabWallpapers.enabled" = false;
              "browser.newtabpage.activity-stream.newtabWallpapers.v2.enabled" = false;
              "widget.non-native-theme.scrollbar.style" = 0;
              "accessibility.typeaheadfind.enablesound" = false;
              "general.autoScroll" = true;
              "gfx.webrender.all" = true;
              "media.ffmpeg.vaapi.enabled" = true;
              "media.rdd-ffmpeg.enabled" = true;
              "widget.dmabuf.force-enabled" = true;
              "media.av1.enabled" = false;
              "media.ffvpx.enabled" = false;
              "media.rdd-vpx.enabled" = false;
              "privacy.donottrackheader.enabled" = true;
              "privacy.trackingprotection.enabled" = true;
              "privacy.trackingprotection.socialtracking.enabled" = true;
              "privacy.userContext.enabled" = true;
              "privacy.userContext.ui.enabled" = true;
              "browser.send_pings" = false;
              "app.normandy.enabled" = false;
              "app.shield.optoutstudies.enabled" = false;
              "beacon.enabled" = false;
              "device.sensors.enabled" = false;
              "geo.enabled" = false;
              "network.dns.echconfig.enabled" = true;
              "toolkit.telemetry.archive.enabled" = false;
              "toolkit.telemetry.enabled" = false;
              "toolkit.telemetry.server" = "";
              "toolkit.telemetry.unified" = false;
              "extensions.webcompat-reporter.enabled" = false;
              "datareporting.policy.dataSubmissionEnabled" = false;
              "datareporting.healthreport.uploadEnabled" = false;
              "browser.ping-centre.telemetry" = false;
              "browser.urlbar.eventTelemetry.enabled" = false;
              "extensions.pocket.enabled" = false;
              "extensions.abuseReport.enabled" = false;
              "extensions.formautofill.creditCards.enabled" = false;
              "identity.fxaccounts.enabled" = false;
              "identity.fxaccounts.toolbar.enabled" = false;
              "identity.fxaccounts.pairing.enabled" = false;
              "identity.fxaccounts.commands.enabled" = false;
              "browser.contentblocking.report.lockwise.enabled" = false;
              "browser.uitour.enabled" = false;
              "browser.newtabpage.activity-stream.showSponsored" = false;
              "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
              "browser.eme.ui.enabled" = false;
              "media.eme.enabled" = false;
              "network.predictor.enabled" = false;
              "browser.urlbar.speculativeConnect.enabled" = false;
              "dom.push.enabled" = false;
              "dom.push.connection.enabled" = false;
              "dom.battery.enabled" = false;
              "signon.autofillForms" = false;
              "signon.firefoxRelay.feature" = "disabled";
              "signon.generation.enabled" = false;
              "signon.management.page.breach-alerts.enabled" = false;
              "browser.urlbar.suggest.weather" = false;
            };
            search = {
              force = true;
              default = "google";
              order = [
                "google"
                "duckduckgo"
                "youtube"
                "nixos options"
                "nix packages"
                "github"
                "hackernews"
                "homemanager"
                "nixvim"
              ];
              engines = {
                "bing" = {
                  metaData = {
                    hidden = true;
                  };
                };
                "amazon.com" = {
                  metaData = {
                    hidden = true;
                  };
                };
                "nixvim" = {
                  icon = "https://github.com/nix-community/nixvim/raw/main/assets/nixvim_logo.svg";
                  updateInterval = 24 * 60 * 60 * 1000;
                  definedAliases = [
                    "@v"
                  ];
                  urls = [
                    {
                      template = "https://nix-community.github.io/nixvim";
                      params = [
                        {
                          name = "search";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                };
                "youtube" = {
                  icon = "https://youtube.com/favicon.ico";
                  updateInterval = 24 * 60 * 60 * 1000;
                  definedAliases = [
                    "@yt"
                  ];
                  urls = [
                    {
                      template = "https://www.youtube.com/results";
                      params = [
                        {
                          name = "search_query";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                };
                "nix packages" = {
                  icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                  definedAliases = [
                    "@np"
                  ];
                  urls = [
                    {
                      template = "https://search.nixos.org/packages";
                      params = [
                        {
                          name = "type";
                          value = "packages";
                        }
                        {
                          name = "query";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                };
                "nixos options" = {
                  icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                  definedAliases = [
                    "@no"
                  ];
                  urls = [
                    {
                      template = "https://search.nixos.org/options";
                      params = [
                        {
                          name = "channel";
                          value = "unstable";
                        }
                        {
                          name = "query";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                };
                "github" = {
                  icon = "https://github.com/favicon.ico";
                  updateInterval = 24 * 60 * 60 * 1000;
                  definedAliases = [
                    "@gh"
                  ];
                  urls = [
                    {
                      template = "https://github.com/search";
                      params = [
                        {
                          name = "q";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                };
                "homemanager" = {
                  icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                  definedAliases = [
                    "@hm"
                  ];
                  urls = [
                    {
                      template = "https://mipmip.github.io/home-manager-option-search/";
                      params = [
                        {
                          name = "query";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                };
                "hackernews" = {
                  icon = "https://hn.algolia.com/favicon.ico";
                  updateInterval = 24 * 60 * 60 * 1000;
                  definedAliases = [
                    "@hn"
                  ];
                  urls = [
                    {
                      template = "https://hn.algolia.com/";
                      params = [
                        {
                          name = "query";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                };
              };
            };
          };
          work = {
            id = 1;
            isDefault = false;
            extraConfig = ''
              ${lib.replaceStrings [ "); [" ] [ "); // [" ] (lib.readFile "${betterfox}/Securefox.js")}
              ${lib.replaceStrings [ "); [" ] [ "); // [" ] (lib.readFile "${betterfox}/Fastfox.js")}
              ${lib.replaceStrings [ "); [" ] [ "); // [" ] (lib.readFile "${betterfox}/Peskyfox.js")}
            '';
            settings = {
              "intl.accept_languages" = "en-US,en";
              "browser.startup.page" = 3;
              "browser.aboutConfig.showWarning" = false;
              "browser.ctrlTab.sortByRecentlyUsed" = false;
              "browser.download.useDownloadDir" = false;
              "browser.translations.neverTranslateLanguages" = "de";
              "privacy.clearOnShutdown.history" = false;
              "devtools.chrome.enabled" = true;
              "browser.tabs.crashReporting.sendReport" = false;
              "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
              "svg.context-properties.content.enabled" = false;
              "browser.newtabpage.activity-stream.newtabWallpapers.enabled" = false;
              "browser.newtabpage.activity-stream.newtabWallpapers.v2.enabled" = false;
              "widget.non-native-theme.scrollbar.style" = 0;
              "accessibility.typeaheadfind.enablesound" = false;
              "general.autoScroll" = true;
              "gfx.webrender.all" = true;
              "media.ffmpeg.vaapi.enabled" = true;
              "media.rdd-ffmpeg.enabled" = true;
              "widget.dmabuf.force-enabled" = true;
              "media.av1.enabled" = false;
              "media.ffvpx.enabled" = false;
              "media.rdd-vpx.enabled" = false;
              "privacy.donottrackheader.enabled" = true;
              "privacy.trackingprotection.enabled" = true;
              "privacy.trackingprotection.socialtracking.enabled" = true;
              "privacy.userContext.enabled" = true;
              "privacy.userContext.ui.enabled" = true;
              "browser.send_pings" = false;
              "app.normandy.enabled" = false;
              "app.shield.optoutstudies.enabled" = false;
              "beacon.enabled" = false;
              "device.sensors.enabled" = false;
              "geo.enabled" = false;
              "network.dns.echconfig.enabled" = true;
              "toolkit.telemetry.archive.enabled" = false;
              "toolkit.telemetry.enabled" = false;
              "toolkit.telemetry.server" = "";
              "toolkit.telemetry.unified" = false;
              "extensions.webcompat-reporter.enabled" = false;
              "datareporting.policy.dataSubmissionEnabled" = false;
              "datareporting.healthreport.uploadEnabled" = false;
              "browser.ping-centre.telemetry" = false;
              "browser.urlbar.eventTelemetry.enabled" = false;
              "extensions.pocket.enabled" = false;
              "extensions.abuseReport.enabled" = false;
              "extensions.formautofill.creditCards.enabled" = false;
              "identity.fxaccounts.enabled" = false;
              "identity.fxaccounts.toolbar.enabled" = false;
              "identity.fxaccounts.pairing.enabled" = false;
              "identity.fxaccounts.commands.enabled" = false;
              "browser.contentblocking.report.lockwise.enabled" = false;
              "browser.uitour.enabled" = false;
              "browser.newtabpage.activity-stream.showSponsored" = false;
              "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
              "browser.eme.ui.enabled" = false;
              "media.eme.enabled" = false;
              "network.predictor.enabled" = false;
              "browser.urlbar.speculativeConnect.enabled" = false;
              "dom.push.enabled" = false;
              "dom.push.connection.enabled" = false;
              "dom.battery.enabled" = false;
              "signon.autofillForms" = false;
              "signon.firefoxRelay.feature" = "disabled";
              "signon.generation.enabled" = false;
              "signon.management.page.breach-alerts.enabled" = false;
              "browser.urlbar.suggest.weather" = false;
            };
          };
        };
      };
    };

    home = {
      packages = with pkgs; [
        betterfox
      ];
      sessionVariables = {
        MOZ_WEBRENDER = 1;
        MOZ_USE_XINPUT2 = 1;
      };
    };
  };
}

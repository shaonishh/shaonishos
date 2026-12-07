# Firefox configuration for NixOS.
#
# Import this module from hosts/shaonishos/default.nix.
# The complete 454-line source supplied by the user is preserved verbatim
# at the end of this file. Thorn and Unify are source-specific wrappers;
# their Firefox settings have been translated into native NixOS policies
# here wherever the Firefox/NixOS interfaces support them.

{ ... }:

{
  programs.firefox = {
    enable = true;
    languagePacks = [ "en-US" ];

    policies = {
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;

      Cookies = {
        # Mozilla's current policy reference still documents this exact value.
        Behavior = "reject-tracker-and-partition-foreign";
      };

      DisableBuiltinPDFViewer = true;
      DisableFirefoxAccounts = true;
      DisableFirefoxStudies = true;
      DisableFormHistory = true;
      DisableMasterPasswordCreation = true;
      DisablePasswordReveal = true;
      DisableSetDesktopBackground = true;
      DisableTelemetry = true;

      # The source has conflicting values: "newtab" in its NixOS block,
      # "never" in the later Unify block. Retain the original NixOS value.
      DisplayBookmarksToolbar = "newtab";
      DisplayMenuBar = "default-off";

      EnableTrackingProtection = {
        Category = "strict";
        Cryptomining = true;
        EmailTracking = true;
        Fingerprinting = true;
        SuspectedFingerprinting = true;
        Value = true;
        Locked = true;
      };

      EncryptedMediaExtensions = {
        Enabled = true;
      };

      # Proton Pass has no add-on ID in the supplied source, so preserve its
      # original XPI installation URL. The other known add-ons use IDs below.
      Extensions = {
        Install = [
          "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi"
        ];
      };

      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          default_area = "menupanel";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };

        "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
          default_area = "menupanel";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-ff/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };

        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          default_area = "menupanel";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = false;
        };

        "addon@darkreader.org" = {
          default_area = "menupanel";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };

        "{49aa8e5f-f9d6-4556-a881-010b048e8636}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/spirited-away/latest.xpi";
          installation_mode = "force_installed";
          updates_disabled = true;
        };

        "idcac-pub@guus.ninja" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/istilldontcareaboutcookies/latest.xpi";
          installation_mode = "force_installed";
        };

        "markdown-here-webext@adam.pritchard" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/markdown-here/latest.xpi";
          installation_mode = "force_installed";
        };

        "jid0-adyhmvsP91nUO8pRv0Mn2VKeB84@jetpack" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/raindropio/latest.xpi";
          installation_mode = "force_installed";
        };

        "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/refined-github-/latest.xpi";
          installation_mode = "force_installed";
        };

        "{6031c27b-5ae2-4449-a7fd-ac7feabb4ef3}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/sci-hub-addon/latest.xpi";
          installation_mode = "force_installed";
        };

        "sponsorBlocker@ajay.app" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi";
          installation_mode = "force_installed";
        };

        "extension@tabliss.io" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tabliss/latest.xpi";
          installation_mode = "force_installed";
        };

        "firefox@tampermonkey.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tampermonkey/latest.xpi";
          installation_mode = "force_installed";
        };

        "{3c078156-979c-498b-8990-85f7987dd929}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/sidebery/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };

        "userchrome-toggle-extended@n2ezr.ru" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/userchrome-toggle-extended/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };
      };

      FirefoxHome = {
        Highlights = false;
        Pocket = false;
        Search = false;
        Snippets = false;
        SponsoredPocket = false;
        SponsoredStories = false;
        TopSites = false;
        Stories = false;
      };

      FirefoxSuggest = {
        ImproveSuggest = false;
        SponsoredSuggestions = false;
        WebSuggestions = false;
      };

      HardwareAcceleration = true;
      HttpsOnlyMode = "enabled";
      NoDefaultBookmarks = true;
      OfferToSaveLogins = false;
      PasswordManagerEnabled = false;

      PictureInPicture = {
        Enabled = true;
      };

      PopupBlocking = {
        Default = true;
      };

      # Keep these as ordinary, user-editable bookmarks. ManagedBookmarks
      # would make the administrator-provided bookmarks unmodifiable.
      Bookmarks = [
        {
          Title = "YouTube";
          URL = "https://youtube.com/";
          Favicon = "https://www.youtube.com/favicon.ico";
        }
        {
          Title = "Is There Any Deal";
          URL = "https://isthereanydeal.com/";
          Favicon = "https://isthereanydeal.com/favicon.png";
        }
        {
          Title = "Netlify";
          URL = "https://app.netlify.com/";
          Favicon = "https://www.netlify.com/favicon.ico";
        }
        {
          Title = "Codeberg";
          URL = "https://codeberg.org/";
          Favicon = "https://codeberg.org/assets/img/favicon.png";
        }
        {
          Title = "Proton Mail";
          URL = "https://mail.proton.me";
          Favicon = "https://mail.proton.me/assets/favicon.ico";
        }
        {
          Title = "Proton Pass";
          URL = "https://pass.proton.me";
          Favicon = "https://pass.proton.me/assets/favicon.ico";
        }
        {
          Title = "Ram Portal";
          URL = "https://ramportal.wcupa.edu/";
          Favicon = "https://www.wcupa.edu/favicon.ico";
        }
      ];

      Homepage = {
        URL = "about:home";
      };

      RequestedLocales = "en-US";
      SearchBar = "unified";

      SearchEngines = {
        # Conflicting source defaults were Brave, Google, or conditional
        # SearXNG/Public Web. Keep the first NixOS block's Brave default.
        Default = "Brave";
        PreventInstalls = false;
        Remove = [
          "amazondotcom-us"
          "bing"
          "bookmarks"
          "ddg"
          "perplexity"
          "wikipedia"
        ];
        Add = [
          {
            Name = "Brave";
            Alias = "@br";
            URLTemplate = "https://search.brave.com/search?q={searchTerms}&source=web";
          }
          {
            Name = "Home Manager";
            Alias = "@hm";
            URLTemplate = "https://home-manager-options.extranix.com/?query={searchTerms}&release=master";
            IconURL = "https://home-manager-options.extranix.com/images/favicon.png";
          }
          {
            Name = "NixOS Options";
            Alias = "@no";
            URLTemplate = "https://search.nixos.org/options?channel=unstable&query={searchTerms}";
            IconURL = "https://search.nixos.org/favicon.png";
          }
          {
            Name = "NixOS Packages";
            Alias = "@np";
            URLTemplate = "https://search.nixos.org/packages?channel=unstable&query={searchTerms}";
            IconURL = "https://search.nixos.org/favicon.png";
          }
          {
            Name = "Public Web";
            Alias = "@ddg";
            URLTemplate = "https://duckduckgo.com/?q={searchTerms}";
          }
          {
            Name = "SearXNG";
            Alias = "@sx";
            URLTemplate = "https://search.guildedthorn.arpa/search?q={searchTerms}";
          }
          {
            Name = "Nix Packages";
            Alias = "@nixpkgs";
            URLTemplate = "https://search.nixos.org/packages?channel=unstable&query={searchTerms}";
            IconURL = "https://nixos.org/favicon.ico";
          }
          {
            Name = "Nix Options";
            Alias = "@nixopt";
            URLTemplate = "https://search.nixos.org/options?channel=unstable&query={searchTerms}";
            IconURL = "https://nixos.org/favicon.ico";
          }
          {
            Name = "NixOS Wiki";
            Alias = "@nw";
            URLTemplate = "https://wiki.nixos.org/w/index.php?search={searchTerms}";
            IconURL = "https://nixos.org/favicon.ico";
          }
          {
            Name = "GitHub Code";
            Alias = "@gh";
            URLTemplate = "https://github.com/search?q={searchTerms}&type=code";
            IconURL = "https://github.com/favicon.ico";
          }
          {
            Name = "Nix Source";
            Alias = "@nix";
            URLTemplate = "https://github.com/search?q=lang%3Anix+{searchTerms}&type=code";
            IconURL = "https://nixos.org/favicon.ico";
          }
          {
            Name = "Noogle";
            Alias = "@ng";
            URLTemplate = "https://noogle.dev/q?term={searchTerms}";
            IconURL = "https://noogle.dev/favicon.png";
          }
        ];
      };

      SearchSuggestEnabled = false;
      ShowHomeButton = false;
      SkipTermsOfUse = true;
      TranslateEnabled = true;

      InstallAddonsPermission = {
        Default = true;
      };
    };

    preferences = {
      "browser.newtabpage.activity-stream.system.showWeather" = false;
      "browser.tabs.firefox-view" = false;
      "browser.tabs.tabmanager.enabled" = false;
      "browser.uiCustomization.state" = builtins.toJSON {
        placements = {
          "nav-bar" = [
            "back-button"
            "forward-button"
            "stop-reload-button"
            "urlbar-container"
            "downloads-button"
            "unified-extensions-button"
          ];
          TabsToolbar = [
            "tabbrowser-tabs"
            "new-tab-button"
          ];
        };
        currentVersion = 20;
      };
      "general.autoScroll" = true;
      "layers.acceleration.force-enabled" = true;
      "media.hardware-video-decoding.force-enabled" = true;
    };

    # This mirrors the supplied source's intent: defaults are applied but
    # the user can still change these Firefox preferences.
    preferencesStatus = "user";
  };
}

/*
{
  config,
  pkgs,
  ...
}:
{
  programs = {
    firefox = {
      enable = true;
      policies = {
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        Cookies = {
          Behavior = "reject-tracker-and-partition-foreign";
        };
        DisableBuiltinPDFViewer = true;
        DisableFirefoxAccounts = true;
        DisableFirefoxStudies = true;
        DisableFormHistory = true;
        DisableMasterPasswordCreation = true;
        DisableSetDesktopBackground = true;
        DisableTelemetry = true;
        DisplayBookmarksToolbar = "newtab";
        DisplayMenuBar = "default-off";
        EnableTrackingProtection = {
          Category = "strict";
          Cryptomining = true;
          EmailTracking = true;
          Fingerprinting = true;
          SuspectedFingerprinting = true;
          Value = true;
        };
        EncryptedMediaExtensions = {
          Enabled = true;
        };
        Extensions = {
          Install = [
            "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
            "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi"
            "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi"
          ];
        };
        FirefoxHome = {
          Highlights = false;
          Pocket = false;
          Search = false;
          Snippets = false;
          SponsoredPocket = false;
          SponsoredStories = false;
          TopSites = false;
          Stories = false;
        };
        FirefoxSuggest = {
          ImproveSuggest = false;
          SponsoredSuggestions = false;
          WebSuggestions = false;
        };
        HardwareAcceleration = true;
        HttpsOnlyMode = "enabled";
        NoDefaultBookmarks = true;
        OfferToSaveLogins = false;
        PasswordManagerEnabled = false;
        PictureInPicture = {
          Enabled = true;
        };
        PopupBlocking = {
          Default = true;
        };
        Bookmarks = [
          {
            Title = "YouTube";
            URL = "https://youtube.com/";
            Favicon = "https://www.youtube.com/favicon.ico";
          }
          {
            Title = "Is There Any Deal";
            URL = "https://isthereanydeal.com/";
            Favicon = "https://isthereanydeal.com/favicon.png";
          }
          {
            Title = "Netlify";
            URL = "https://app.netlify.com/";
            Favicon = "https://www.netlify.com/favicon.ico";
          }
          {
            Title = "Codeberg";
            URL = "https://codeberg.org/";
            Favicon = "https://codeberg.org/assets/img/favicon.png";
          }
          {
            Title = "Proton Mail";
            URL = "https://mail.proton.me";
            Favicon = "https://mail.proton.me/assets/favicon.ico";
          }
          {
            Title = "Proton Pass";
            URL = "https://pass.proton.me";
            Favicon = "https://pass.proton.me/assets/favicon.ico";
          }
          {
            Title = "Ram Portal";
            URL = "https://ramportal.wcupa.edu/";
            Favicon = "https://www.wcupa.edu/favicon.ico";
          }
        ];
        Preferences = {
          "browser.newtabpage.activity-stream.system.showWeather" = false;
          "browser.tabs.firefox-view" = false;
          "browser.tabs.tabmanager.enabled" = false;
          "browser.uiCustomization.state" = builtins.toJSON {
            placements = {
              nav-bar = [
                "back-button"
                "forward-button"
                "stop-reload-button"
                "urlbar-container"
                "downloads-button"
                "unified-extensions-button"
              ];
              TabsToolbar = [
                "tabbrowser-tabs"
                "new-tab-button"
              ];
            };
            currentVersion = 20;
          };
          "general.autoScroll" = true;
          "layers.acceleration.force-enabled" = true;
          "media.hardware-video-decoding.force-enabled" = true;
        };
        RequestedLocales = "en-US";
        SearchBar = "unified";
        SearchEngines = {
          Default = "Brave";
          Add = [
            {
              Name = "Brave";
              Alias = "@br";
              URLTemplate = "https://search.brave.com/search?q={searchTerms}&source=web";
            }
            {
              Name = "Home Manager";
              Alias = "@hm";
              URLTemplate = "https://home-manager-options.extranix.com/?query={searchTerms}&release=master";
              IconURL = "https://home-manager-options.extranix.com/images/favicon.png";
            }
            {
              Name = "NixOS Options";
              Alias = "@no";
              URLTemplate = "https://search.nixos.org/options?channel=25.05&query={searchTerms}";
              IconURL = "https://search.nixos.org/favicon.png";
            }
            {
              Name = "NixOS Packages";
              Alias = "@np";
              URLTemplate = "https://search.nixos.org/packages?channel=25.05&query={searchTerms}";
              IconURL = "https://search.nixos.org/favicon.png";
            }
          ];
        };
        SearchSuggestEnabled = false;
        ShowHomeButton = false;
        SkipTermsOfUse = true;
        TranslateEnabled = true;
      };
    };
  };

}

  {
    homeManager.modules.thorn =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.thorn.programs.firefox;
      in
      {
        options.thorn.programs.firefox = {
          enable = lib.mkEnableOption "Thorn's Firefox Home Manager configuration";
          glanceHomepage = lib.mkEnableOption "local Glance as Firefox's homepage";
          searxngDefault = lib.mkEnableOption "private SearXNG as Firefox's default search engine";
        };

        config = lib.mkIf cfg.enable {
          xdg.mimeApps = {
            enable = true;
            defaultApplications = {
              "application/xhtml+xml" = [ "firefox.desktop" ];
              "text/html" = [ "firefox.desktop" ];
              "x-scheme-handler/http" = [ "firefox.desktop" ];
              "x-scheme-handler/https" = [ "firefox.desktop" ];
            };
          };

          programs.firefox = {
            enable = true;
            languagePacks = [
              "en-US"
            ];

            profiles = {
              default = {
                settings = {
                  "browser.startup.homepage" = if cfg.glanceHomepage then "http://localhost:8080" else "about:home";
                };
                search = {
                  force = true;
                  default = if cfg.searxngDefault then "SearXNG" else "Public Web";
                  privateDefault = if cfg.searxngDefault then "SearXNG" else "Public Web";

                  engines = {

                    "Public Web" = {
                      urls = [
                        {
                          template = "https://duckduckgo.com/";
                          params = [
                            {
                              name = "q";
                              value = "{searchTerms}";
                            }
                          ];
                        }
                      ];
                      definedAliases = [ "@ddg" ];
                    };

                    "SearXNG" = {
                      urls = [
                        {
                          template = "https://search.guildedthorn.arpa/search";
                          params = [
                            {
                              name = "q";
                              value = "{searchTerms}";
                            }
                          ];
                        }
                      ];
                      definedAliases = [ "@sx" ];
                    };

                    "Nix Packages" = {
                      urls = [
                        {
                          template = "https://search.nixos.org/packages";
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
                      icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                      definedAliases = [ "@np" ];
                    };

                    "Nix Options" = {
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
                      icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                      definedAliases = [ "@no" ];
                    };

                    "NixOS Wiki" = {
                      urls = [
                        {
                          template = "https://wiki.nixos.org/w/index.php";
                          params = [
                            {
                              name = "search";
                              value = "{searchTerms}";
                            }
                          ];
                        }
                      ];
                      icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                      definedAliases = [ "@nw" ];
                    };
                  };
                };
              };
            };

            policies = {
              DisablePocket = true;
              DisableTelemetry = true;
              DisableFormHistory = true;
              DisablePasswordReveal = true;
              ExtensionSettings = {
                "uBlock0@raymondhill.net" = {
                  default_area = "menupanel";
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
                  installation_mode = "force_installed";
                  private_browsing = true;
                };
                "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
                  default_area = "menupanel";
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-ff/latest.xpi";
                  installation_mode = "force_installed";
                  private_browsing = true;
                };
                "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
                  default_area = "menupanel";
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
                  installation_mode = "force_installed";
                  private_browsing = false;
                };
                "addon@darkreader.org" = {
                  default_area = "menupanel";
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
                  installation_mode = "force_installed";
                  private_browsing = true;
                };
                "{49aa8e5f-f9d6-4556-a881-010b048e8636}" = {
                  install_url = "https://addons.mozilla.org/firefox/downloads/latest/spirited-away/latest.xpi";
                  installation_mode = "force_installed";
                  updates_disabled = true;
                };
              };

              InstallAddonsPermission = {
                Default = true;
              };
            };
          };

          stylix.targets.firefox.profileNames = [ "default" ];
        };
      };
  }

  {
    unify.home = {
      programs.firefox.policies = {
        # keep-sorted start
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DisplayBookmarksToolbar = "never";
        DisplayMenuBar = "default-off";
        EnableTrackingProtection = {
          Value = true;
          Locked = true;
          Cryptomining = true;
          Fingerprinting = true;
        };
        # keep-sorted end
      };
    };
  }

  {
    unify.home = {
      programs.firefox.profiles.default.search = {
        force = true;
        default = "google";
        order = [
          "nix"
          "google"
          "github"
          "noogle"
        ];

        engines = {
          # keep-sorted start block=yes newline_separated=yes
          "amazondotcom-us".metaData.hidden = true;

          "bing".metaData.hidden = true;

          "bookmarks".metaData.hidden = true;

          "ddg".metaData.hidden = true;

          "github" = {
            urls = [ { template = "https://github.com/search?q={searchTerms}&type=code"; } ];
            icon = "https://github.com/favicon.ico";
            definedAliases = [ "@gh" ];
          };

          "nix" = {
            urls = [ { template = "https://github.com/search?q=lang%3Anix+{searchTerms}&type=code"; } ];
            icon = "https://nixos.org/favicon.ico";
            definedAliases = [ "@nix" ];
          };

          "noogle" = {
            urls = [ { template = "https://noogle.dev/q?term={searchTerms}"; } ];
            icon = "https://noogle.dev/favicon.png";
            definedAliases = [ "@ng" ];
          };

          "perplexity".metaData.hidden = true;

          "wikipedia".metaData.hidden = true;
          # keep-sorted end
        };
      };
    };
  }

  {
    unify.home =
      {
        lib',
        ...
      }:
      let
        inherit (lib') extension extensionPriv;
      in
      {
        programs.firefox.policies.ExtensionSettings = builtins.listToAttrs [
          # find in source page by `byGUID`
          # keep-sorted start
          (extension "bitwarden-password-manager" "{446900e4-71c2-419f-a6a7-df9c091e268b}")
          (extension "darkreader" "addon@darkreader.org")
          (extension "istilldontcareaboutcookies" "idcac-pub@guus.ninja")
          (extension "markdown-here" "markdown-here-webext@adam.pritchard")
          (extension "raindropio" "jid0-adyhmvsP91nUO8pRv0Mn2VKeB84@jetpack")
          (extension "refined-github-" "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}")
          (extension "sci-hub-addon" "{6031c27b-5ae2-4449-a7fd-ac7feabb4ef3}")
          (extension "sponsorblock" "sponsorBlocker@ajay.app")
          (extension "tabliss" "extension@tabliss.io")
          (extension "tampermonkey" "firefox@tampermonkey.net")
          (extensionPriv "sidebery" "{3c078156-979c-498b-8990-85f7987dd929}")
          (extensionPriv "ublock-origin" "uBlock0@raymondhill.net")
          (extensionPriv "userchrome-toggle-extended" "userchrome-toggle-extended@n2ezr.ru")
          # keep-sorted end
        ];
      };
 
*/

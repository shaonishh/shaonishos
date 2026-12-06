# Firefox policies (adapted from another config): work for every profile, so your current
# profile, logins and bookmarks stay as they are. Firefox itself is enabled in packages.nix.
{ ... }:
{
  programs.firefox = {
    policies = {
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      Cookies.Behavior = "reject-tracker-and-partition-foreign";
      DisableFirefoxStudies = true;
      DisableFormHistory = true;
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
      EncryptedMediaExtensions.Enabled = true;
      Extensions.Install = [
        "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
        "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi"
      ];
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
      PictureInPicture.Enabled = true;
      PopupBlocking.Default = true;
      RequestedLocales = "en-US";
      SearchBar = "unified";
      SearchSuggestEnabled = false;
      ShowHomeButton = false;
      SkipTermsOfUse = true;
      TranslateEnabled = true;
      SearchEngines.Add = [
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
      ];
    };

    preferences = {
      "general.autoScroll" = true;
      "layers.acceleration.force-enabled" = true;
      "media.hardware-video-decoding.force-enabled" = true;
      "browser.newtabpage.activity-stream.system.showWeather" = false;
    };
  };
}

{ ... }:
{
  # Firefox profile folder name, taken from ~/.config/mozilla/firefox.
  # After a reinstall Firefox picks a new random name: update it here.
  xdg.configFile."mozilla/firefox/ee8wn2z0.default/chrome/userChrome.css".source =
    ./firefox-userChrome.css;
}

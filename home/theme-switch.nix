{ pkgs, ... }:
let
  terminals = import ../lib/terminals.nix;
  alacrittyColors = import ../lib/alacritty-colors.nix { inherit pkgs; };
  pinkToml = alacrittyColors.mk "pink" terminals.pink;
  gruvboxToml = alacrittyColors.mk "gruvbox" terminals.gruvbox;
in
{
  home.packages = [
    (pkgs.writeShellScriptBin "shaonishos-theme" ''
      set -eu

      current="$(noctalia msg color-scheme-get 2>/dev/null || true)"

      case "''${1:-toggle}" in
        pink | macos) target=macos ;;
        gruvbox) target=gruvbox ;;
        *)
          case "$current" in
            *gruvbox*) target=macos ;;
            *) target=gruvbox ;;
          esac
          ;;
      esac

      if [ "$target" = gruvbox ]; then
        mode=dark
        colors=${gruvboxToml}
      else
        mode=light
        colors=${pinkToml}
      fi

      noctalia msg theme-mode-set "$mode"
      noctalia msg color-scheme-set custom "$target"

      state="''${XDG_STATE_HOME:-$HOME/.local/state}/shaonishos"
      ${pkgs.coreutils}/bin/mkdir -p "$state"
      ${pkgs.coreutils}/bin/cp "$colors" "$state/alacritty-colors.toml.new"
      ${pkgs.coreutils}/bin/chmod 644 "$state/alacritty-colors.toml.new"
      ${pkgs.coreutils}/bin/mv -f "$state/alacritty-colors.toml.new" "$state/alacritty-colors.toml"
    '')
  ];
}

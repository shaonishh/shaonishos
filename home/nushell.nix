# Nushell as an extra shell (adapted from another config). zsh stays your login shell.
# Alacritty starts nushell; type `zsh` or `bash` inside it to switch, `exit` to come back.
{ ... }:
{
  programs.nushell = {
    enable = true;
    loadSessionVariables = true;

    environmentVariables = {
      CARAPACE_BRIDGES = "zsh,bash";
    };

    extraConfig = ''
      $env.config.show_banner = false
      $env.config.completions.case_sensitive = false
      $env.config.completions.quick = true
      $env.config.completions.partial = true
      $env.config.completions.algorithm = "prefix"
    '';
  };

  # Completions for nushell (git, docker, nix, ...); starship, zoxide and direnv hook in by default.
  programs.carapace = {
    enable = true;
    enableNushellIntegration = true;
  };
}

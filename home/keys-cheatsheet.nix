{ ... }:
let
  base = ".local/share/noctalia/dev-plugins/keys";
in
{
  home.file."${base}/plugin.toml".source = ./keys/plugin.toml;
  home.file."${base}/data.luau".source = ./keys/data.luau;
  home.file."${base}/panel.luau".source = ./keys/panel.luau;
}

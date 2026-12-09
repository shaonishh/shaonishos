{ inputs, ... }:
{
  programs.noctalia.settings.plugins.source = [
    {
      name = "community";
      kind = "path";
      location = "${inputs.community-plugins}";
      enabled = true;
    }
  ];
}

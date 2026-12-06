{ inputs, ... }:
{
  imports = [ inputs.luciole.homeModules.default ];

  programs.luciole = {
    enable = true;
    settings = {
      browser = {
        color_scheme = "light";
        background_opacity = 1.0;
        view_mode = "grid";
        show_hidden = false;
        density = "comfortable";
        corner_radius_scale = 1.4;
        always_show_status_bar = true;
        show_preview = true;
        sidebar_width = 220;
        filename_truncation = "middle";
        thumbnail_policy = "local";
      };
    };
  };
}

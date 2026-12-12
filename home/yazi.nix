# Yazi file manager, four-color theme (same four colors as lib/palette.nix).
# Anything not set here follows the terminal colors.
{ palette, ... }:
{
  programs.yazi = {
    enable = true;
    keymap = {
      mgr.prepend_keymap = [
        {
          on = "<A-s>";
          run = ''shell 'speak file "$0" >/dev/null 2>&1 &' --confirm'';
          desc = "Read hovered file aloud";
        }
      ];
    };
    theme = {
      mgr = {
        cwd = { fg = palette.teal; bold = true; };
        hovered = { fg = palette.bg; bg = palette.pink; bold = true; };
        preview_hovered = { fg = palette.bg; bg = palette.pink; };
        find_keyword = { fg = palette.pink; bold = true; underline = true; };
        find_position = { fg = palette.teal; bold = true; };
        marker_copied = { fg = palette.teal; bg = palette.teal; };
        marker_cut = { fg = palette.pink; bg = palette.pink; };
        marker_marked = { fg = palette.teal; bg = palette.teal; };
        marker_selected = { fg = palette.pink; bg = palette.pink; };
        count_copied = { fg = palette.bg; bg = palette.teal; };
        count_cut = { fg = palette.bg; bg = palette.pink; };
        count_selected = { fg = palette.bg; bg = palette.pink; };
        border_style = { fg = palette.ink; };
      };
      tabs = {
        active = { fg = palette.bg; bg = palette.pink; bold = true; };
        inactive = { fg = palette.ink; bg = palette.bg; };
      };
      mode = {
        normal_main = { fg = palette.bg; bg = palette.pink; bold = true; };
        normal_alt = { fg = palette.pink; bg = palette.bg; };
        select_main = { fg = palette.bg; bg = palette.teal; bold = true; };
        select_alt = { fg = palette.teal; bg = palette.bg; };
        unset_main = { fg = palette.bg; bg = palette.ink; bold = true; };
        unset_alt = { fg = palette.ink; bg = palette.bg; };
      };
      status = {
        overall = { fg = palette.ink; bg = palette.bg; };
        progress_label = { fg = palette.bg; bold = true; };
        progress_normal = { fg = palette.teal; bg = palette.bg; };
        progress_error = { fg = palette.pink; bg = palette.bg; };
      };
      input = {
        border = { fg = palette.pink; };
        selected = { reversed = true; };
      };
      select = {
        border = { fg = palette.pink; };
        active = { fg = palette.pink; bold = true; };
        inactive = { fg = palette.ink; };
      };
      tasks = {
        border = { fg = palette.pink; };
        hovered = { fg = palette.bg; bg = palette.pink; };
      };
    };
  };
}

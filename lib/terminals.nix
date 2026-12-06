let
  g = (import ./gruvbox.nix).theme;
  p = import ./palette.nix;
in
{
  gruvbox = {
    background = g.base00;
    foreground = g.base06;
    cursor = g.base06;
    cursorText = g.base00;
    selectionBg = g.base02;
    selectionFg = g.base06;
    normal = {
      black = g.base00;
      red = g.base08;
      green = g.base0B;
      yellow = g.base0A;
      blue = g.base0D;
      magenta = g.base0E;
      cyan = g.base0C;
      white = g.base05;
    };
    bright = {
      black = g.base03;
      red = g.base08;
      green = g.base0B;
      yellow = g.base0A;
      blue = g.base0D;
      magenta = g.base0E;
      cyan = g.base0C;
      white = g.base07;
    };
  };

  pink = {
    background = p.bg;
    foreground = p.ink;
    cursor = p.ink;
    cursorText = p.bg;
    selectionBg = p.pink;
    selectionFg = p.bg;
    normal = p.ansi.normal;
    bright = p.ansi.bright;
  };
}

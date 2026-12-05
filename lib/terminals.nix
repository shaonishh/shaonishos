let
  g = (import ./gruvbox.nix).theme;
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
    background = "#FBEFE4";
    foreground = "#4A3B3B";
    cursor = "#3E7C7B";
    cursorText = "#FBEFE4";
    selectionBg = "#F7CBD8";
    selectionFg = "#4A3B3B";
    normal = {
      black = "#4A3B3B";
      red = "#B83A5A";
      green = "#3F7A4A";
      yellow = "#9A6A1A";
      blue = "#3B6FB0";
      magenta = "#A04A8C";
      cyan = "#2F7F7B";
      white = "#A89888";
    };
    bright = {
      black = "#6E5B5B";
      red = "#D0506F";
      green = "#4F9A5C";
      yellow = "#B8842A";
      blue = "#4F86C9";
      magenta = "#B863A3";
      cyan = "#3E9A95";
      white = "#8A7A72";
    };
  };
}

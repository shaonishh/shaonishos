{ pkgs }:
{
  mk =
    name: c:
    pkgs.writeText "alacritty-colors-${name}.toml" ''
      [colors.primary]
      background = "${c.background}"
      foreground = "${c.foreground}"

      [colors.cursor]
      cursor = "${c.cursor}"
      text = "${c.cursorText}"

      [colors.selection]
      background = "${c.selectionBg}"
      text = "${c.selectionFg}"

      [colors.normal]
      black = "${c.normal.black}"
      red = "${c.normal.red}"
      green = "${c.normal.green}"
      yellow = "${c.normal.yellow}"
      blue = "${c.normal.blue}"
      magenta = "${c.normal.magenta}"
      cyan = "${c.normal.cyan}"
      white = "${c.normal.white}"

      [colors.bright]
      black = "${c.bright.black}"
      red = "${c.bright.red}"
      green = "${c.bright.green}"
      yellow = "${c.bright.yellow}"
      blue = "${c.bright.blue}"
      magenta = "${c.bright.magenta}"
      cyan = "${c.bright.cyan}"
      white = "${c.bright.white}"
    '';
}

# The ONLY four colors. Every other file in the system points at these.
# The website (site-src/style.css) uses the same four hex values.
rec {
  bg = "#F9F9F7";    # the one background: terminal, desktop, website (the Claude app reply-area color, measured from a screenshot)
  ink = "#231C1A";   # the "black": warm dark brown-black
  teal = "#17615D";
  pink = "#A81F58";

  # Names other files already use. They all resolve to the four colors above.
  cream = bg;
  surface = bg;
  text = ink;
  muted = ink;
  rose = pink;
  deepTeal = teal;
  error = pink;

  # Terminal colors, using only the four colors.
  # Edit this one block if you want different colors in terminal programs.
  ansi = {
    normal = {
      black = ink;
      red = pink;
      green = teal;
      yellow = ink;
      blue = teal;
      magenta = pink;
      cyan = teal;
      white = ink;
    };
    bright = {
      black = teal;
      red = pink;
      green = teal;
      yellow = ink;
      blue = teal;
      magenta = pink;
      cyan = teal;
      white = ink;
    };
  };

  # Old soft colors, kept only so the dark theme variant keeps working.
  pinkSoft = "#E8A5BE";
  roseSoft = "#D98FA3";
  ansiDark = {
    normal = {
      black = "#1D1D1F";
      red = "#FF3B30";
      green = "#34C759";
      yellow = "#FFCC00";
      blue = "#007AFF";
      magenta = "#AF52DE";
      cyan = "#32ADE6";
      white = "#F5F5F7";
    };
    bright = {
      black = "#6E6E73";
      red = "#FF6961";
      green = "#30D158";
      yellow = "#FFD60A";
      blue = "#0A84FF";
      magenta = "#BF5AF2";
      cyan = "#64D2FF";
      white = "#FFFFFF";
    };
  };
}

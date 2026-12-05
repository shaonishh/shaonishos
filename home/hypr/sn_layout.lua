-- Hyprland's own default tiling: dwindle (binary split), not a scrolling tape.
hl.config({
  general = {
    layout = "dwindle",
  },

  dwindle = {
    force_split = 2,
    smart_resizing = false,
    preserve_split = true,
    split_bias = 1,
  },
})

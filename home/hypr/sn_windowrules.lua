-- Tag rules
hl.window_rule({
  name = "center-float-tag",
  match = { tag = "center-float" },
  stay_focused = true,
  center = true,
  float = true,
  pin = true,
})

hl.window_rule({
  name = "hide rule",
  match = { tag = "hidden" },
  no_screen_share = true,
})

-- General rules
hl.window_rule({
  name = "fix-drag",
  match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  no_focus = true,
})

hl.window_rule({
  name = "suppress-maximize-events",
  match = { class = ".*" },
  suppress_event = "maximize",
})

hl.window_rule({
  name = "move-hyprland-run",
  match = { class = "hyprland-run" },
  move = "20 monitor_h-120",
  float = true,
})

hl.window_rule({
  name = "popin floats",
  match = { float = true },
  animation = "popin",
})

hl.window_rule({
  name = "Picture in Picture",
  match = { title = "^[Pp]icture[- ]in[- ][Pp]icture$" },
  size = { 560, 315 },
  move = { "monitor_w - window_w - 100", "monitor_h - window_h - 100" },
  pin = true,
  float = true,
  no_initial_focus = true,
})

hl.window_rule({
  name = "file-chooser",
  match = { class = "^FileChooser$" },
  size = { "monitor_w * 0.6", "monitor_h * 0.7" },
  tag = "+center-float",
})

hl.window_rule({
  name = "center screen share",
  match = { initial_title = "Select what to share" },
  tag = "+center-float",
})

-- Windows that should never show up in screen shares
for i, title in ipairs({ "login", "signin", "[Ll]og in", "[Ss]ign in", "[Mm]ail" }) do
  hl.window_rule({
    name = "hidden-title-" .. i,
    match = { title = title },
    tag = "+hidden",
  })
end

-- Your apps (carried over from the niri setup)
hl.window_rule({
  name = "noctalia-settings",
  match = { class = "dev.noctalia.Noctalia" },
  float = true,
  size = { 1080, 920 },
})

hl.window_rule({
  name = "pavucontrol-float",
  match = { class = "^org.pulseaudio.pavucontrol$" },
  float = true,
})

hl.window_rule({
  name = "imv-float",
  match = { class = "^imv" },
  float = true,
  size = { 1100, 760 },
})

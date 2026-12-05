local ipc = "noctalia msg "

-- Noctalia layer rules (from the Noctalia docs)
hl.layer_rule({
  name = "noctalia-no-anim",
  match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
  no_anim = true,
})

hl.layer_rule({
  name = "noctalia-blur",
  match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
  ignore_alpha = 0.5,
  blur = true,
  blur_popups = true,
})

-- Apps
hl.bind("SUPER + Return", hl.dsp.exec_cmd("alacritty"))
hl.bind("SUPER + B", hl.dsp.exec_cmd("firefox"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus"))
hl.bind("SUPER + SHIFT + L", hl.dsp.exec_cmd("luciole"))
hl.bind("SUPER + C", hl.dsp.exec_cmd("discord"))
hl.bind("SUPER + A", hl.dsp.exec_cmd("pavucontrol"))
hl.bind("SUPER + T", hl.dsp.exec_cmd("alacritty -e yazi"))

-- Noctalia panels
hl.bind("SUPER + space", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind("SUPER + S", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"))
hl.bind("SUPER + SHIFT + comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"))
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"))
hl.bind("SUPER + P", hl.dsp.exec_cmd(ipc .. "panel-toggle session"))
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd(ipc .. "panel-toggle session"))
hl.bind("SUPER + Escape", hl.dsp.exec_cmd(ipc .. "session lock"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold reverse"))

hl.bind("SUPER + W", hl.dsp.exec_cmd(ipc .. "wallpaper-random"))
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd(ipc .. "panel-toggle wallpaper"))
hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("shaonishos-theme"))
hl.bind("SUPER + N", hl.dsp.exec_cmd(ipc .. "nightlight-toggle"))

-- Volume / brightness / mic (Noctalia OSD)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(ipc .. "mic-mute"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"), { locked = true, repeating = true })
hl.bind("SUPER + ALT + Up", hl.dsp.exec_cmd(ipc .. "brightness-up"), { repeating = true })
hl.bind("SUPER + ALT + Down", hl.dsp.exec_cmd(ipc .. "brightness-down"), { repeating = true })
hl.bind("SUPER + ALT + Right", hl.dsp.exec_cmd(ipc .. "volume-up"), { repeating = true })
hl.bind("SUPER + ALT + Left", hl.dsp.exec_cmd(ipc .. "volume-down"), { repeating = true })

-- Screenshots: Print = full screen into satty (annotate), SUPER+SHIFT+S = Noctalia region
hl.bind("Print", hl.dsp.exec_cmd('grim - | satty -f - --copy-command wl-copy --fullscreen -o "$HOME/Pictures/Screenshots/%Y-%m-%d %H:%M:%S.png"'))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd(ipc .. "screenshot-region"))

-- Leave Hyprland
hl.bind("SUPER + SHIFT + E", hl.dsp.exit())

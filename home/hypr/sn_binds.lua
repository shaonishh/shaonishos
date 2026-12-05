local ok_utils, u = pcall(require, "sn_utils")
local dir_table = { h = "left", j = "down", k = "up", l = "right" }

local function focus(key)
  if ok_utils and u then return u.focus(key) end
  return hl.dsp.focus({ direction = dir_table[key] })
end

local function move(key)
  if ok_utils and u then return u.move(key) end
  return hl.dsp.window.move({ direction = dir_table[key] })
end

-- Close / float
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + CTRL + Q", hl.dsp.window.close())
hl.bind("SUPER + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + Backslash", function()
  if ok_utils and u then
    u.float_center()
  else
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
  end
end)

-- Focus windows or workspaces with j/k, windows or monitors with h/l
-- + CTRL = move window. Arrow keys do the same.
for key, arrow in pairs({ h = "Left", j = "Down", k = "Up", l = "Right" }) do
  hl.bind("SUPER + " .. key, focus(key))
  hl.bind("SUPER + " .. arrow, focus(key))
  hl.bind("SUPER + CTRL + " .. key, move(key))
  hl.bind("SUPER + CTRL + " .. arrow, move(key))
end

-- Move/resize windows with SUPER + LMB/RMB
hl.bind("SUPER + mouse:272", function()
  local win = hl.get_active_window()
  if not win then return end
  if not win.floating then return end
  hl.dispatch(hl.dsp.window.drag())
end, { mouse = true })

hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspace scrolling and paging
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + Page_Down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + Page_Up", hl.dsp.focus({ workspace = "e-1" }))

-- Window state
hl.bind("SUPER + CTRL + P", hl.dsp.window.pin({ action = "toggle" }))
hl.bind("SUPER + F", hl.dsp.window.fullscreen_state({ internal = 2, client = 2, action = "toggle", layout_aware = false }))
hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen_state({ internal = 0, client = 2, action = "toggle", layout_aware = false }))

-- Dwindle layout
hl.bind("SUPER + ALT + S", hl.dsp.layout("swapsplit"))
hl.bind("SUPER + M", hl.dsp.layout("movetoroot active unstable"))
hl.bind("SUPER + R", hl.dsp.layout("rotatesplit 90"))
hl.bind("SUPER + SHIFT + R", hl.dsp.layout("rotatesplit -90"))
hl.bind("SUPER + bracketleft", hl.dsp.layout("splitratio -0.1"))
hl.bind("SUPER + bracketright", hl.dsp.layout("splitratio +0.1"))

-- ALT + ` cycles between tiled and floating windows (ALT + Tab is Noctalia's switcher)
hl.bind("ALT + grave", function()
  local window = hl.get_active_window()
  if not window then return end

  if window.floating then
    hl.dispatch(hl.dsp.window.cycle_next({ next = true, tiled = true, floating = false }))
  else
    hl.dispatch(hl.dsp.window.cycle_next({ next = true, tiled = false, floating = true }))
  end
end, { release = true })

-- Hide the active window from screen shares (tag "hidden")
hl.bind("SUPER + period", function()
  local win = hl.get_active_window()
  if not win then return end
  hl.dispatch(hl.dsp.window.tag({ tag = "hidden", window = win }))
end)

-- Media (play/pause/next/prev). Volume and brightness go through Noctalia (OSD) instead.
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })

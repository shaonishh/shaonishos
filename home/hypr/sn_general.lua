hl.config({
  render = {
    direct_scanout = 2,
  },

  cursor = {
    inactive_timeout = 5,
    hide_on_key_press = true,
    zoom_disable_aa = true,
    no_warps = true,
    warp_back_after_non_mouse_input = false,
    warp_on_change_workspace = 2,
    warp_on_toggle_special = 2,
  },

  binds = {
    workspace_back_and_forth = true,
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
    focus_on_activate = true,
    middle_click_paste = false,
  },

  input = {
    kb_layout = "us",
    -- kb_options = "caps:escape", -- uncomment to turn Caps Lock into Escape

    numlock_by_default = true,

    repeat_delay = 300,
    repeat_rate = 35,

    accel_profile = "flat",
    sensitivity = 0,

    follow_mouse = 2,
    mouse_refocus = false,

    focus_on_close = 2,
    float_switch_override_focus = 0,
  },
})

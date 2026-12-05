local c = require("sn_colors")

hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 4,
    col = {
      active_border = c.active,
      inactive_border = c.inactive,
    },
    resize_on_border = false,
    allow_tearing = false,
  },

  decoration = {
    rounding = 0,
    dim_special = 0.8,

    shadow = {
      enabled = true,
      offset = { 6, 6 },
      range = 40,
      scale = 0.98,
      render_power = 4,
      color = "0x88000000",
      color_inactive = "0x64111111",
    },

    -- Blur is on because Noctalia's bar/panels use it (Noctalia docs settings).
    blur = {
      enabled = true,
      xray = true,
      size = 3,
      passes = 2,
      vibrancy = 0.1696,
    },
  },
})

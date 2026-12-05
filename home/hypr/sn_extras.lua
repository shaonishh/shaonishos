-- Colour picker (SUPER + Y)
hl.bind("SUPER + Y", hl.dsp.exec_cmd("sn-color-picker"))

hl.window_rule({
  name = "float-color-picker",
  match = { class = "^color-picker$" },
  size = { 730, 300 },
  float = true,
})

-- satty (screenshot annotation) window
hl.window_rule({
  name = "satty",
  match = { class = "^com.gabm.satty$" },
  float = true,
  no_anim = true,
  fullscreen = true,
})

-- Cursor zoom: SUPER + Z toggles, SUPER + keypad +/- adjusts
local MAX_ZOOM = 5
local MIN_ZOOM = 1
local ZOOM_TOGGLE_FACTOR = 5

local function zoom(offset)
  local current = hl.get_config("cursor.zoom_factor")
  if offset ~= nil then
    current = current + offset
  elseif current ~= MIN_ZOOM then
    current = MIN_ZOOM
  else
    current = ZOOM_TOGGLE_FACTOR
  end
  current = math.max(MIN_ZOOM, math.min(MAX_ZOOM, current))
  hl.config({ cursor = { zoom_factor = current } })
end

hl.bind("SUPER + Z", function() zoom() end)
hl.bind("SUPER + KP_Add", function() zoom(0.5) end)
hl.bind("SUPER + KP_Subtract", function() zoom(-0.5) end)

-- shaonishos Hyprland (Lua). Entry point. Every module is loaded through pcall, so one
-- failing module can never take the rest of the config down. Errors go to:
--   ~/.cache/shaonishos-hypr-errors.log
local cfg = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr/"
package.path = cfg .. "?.lua;" .. package.path

local function log_error(name, err)
  local f = io.open((os.getenv("HOME") or "") .. "/.cache/shaonishos-hypr-errors.log", "a")
  if f then
    f:write(os.date("%F %T") .. "  " .. name .. ": " .. tostring(err) .. "\n")
    f:close()
  end
end

local function load(name)
  local ok, res = pcall(require, name)
  if not ok then log_error(name, res) end
  return ok and res or nil
end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.env("XCURSOR_THEME", "pjsk-yoisaki-kanade-animated")
hl.env("XCURSOR_SIZE", "32")

-- Noctalia is started by the compositor (recommended by the Noctalia docs).
hl.on("hyprland.start", function()
  hl.exec_cmd("noctalia")
end)

utils = load("sn_utils")

for _, m in ipairs({
  "sn_general",
  "sn_appearance",
  "sn_layout",
  "sn_grid",
  "sn_animations",
  "sn_windowrules",
  "sn_workspaces",
  "sn_binds",
  "sn_noctalia",
  "sn_extras",
}) do
  load(m)
end

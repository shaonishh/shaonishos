-- Workspaces 1-5 always exist (Noctalia's indicator shows them all)
for i = 1, 5 do
  hl.workspace_rule({ workspace = i, persistent = true })
end

-- SUPER + [1-0] switch, SUPER + CTRL + [1-0] move the active window
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind("SUPER + CTRL + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Named special workspaces (scratchpads): SUPER + X / G / D, add CTRL to send a window
for key, name in pairs({
  ["X"] = "scratch",
  ["G"] = "games",
  ["D"] = "discord",
}) do
  hl.workspace_rule({
    workspace = "special:" .. name,
    persistent = true,
  })

  hl.bind("SUPER + " .. key, hl.dsp.workspace.toggle_special(name))
  hl.bind("SUPER + CTRL + " .. key, hl.dsp.window.move({ workspace = "special:" .. name }))
end

-- Auto-launch an app the first time an empty scratch workspace opens
local on_created_empty = function(ws)
  local selector = ws.id or ws.name

  local ws_exec = function(cmd)
    hl.dispatch(hl.dsp.exec_cmd(cmd, { workspace = selector }))
  end

  local workspace_action = {
    ["special:scratch"] = function()
      ws_exec("alacritty")
    end,
    ["special:discord"] = function()
      ws_exec("discord")
    end,
  }

  local action = workspace_action[selector]
  if action then action() end
end

local any_workspace_active = function(ws)
  if not ws then
    return
  end
  if ws.windows == 0 then
    on_created_empty(ws)
  end
end

hl.on("workspace.active", any_workspace_active)
hl.on("workspace.special_active", any_workspace_active)

-- "rice" special workspace: grid layout
hl.bind("SUPER + SHIFT + A", hl.dsp.workspace.toggle_special("rice"))
hl.bind("SUPER + CTRL + SHIFT + A", hl.dsp.window.move({ workspace = "special:rice" }))

hl.workspace_rule({
  workspace = "special:rice",
  layout = "lua:grid",
  persistent = true,
})

hl.workspace_rule({
  workspace = "s[true]",
  persistent = true,
  gaps_in = 10,
  gaps_out = 20,
})

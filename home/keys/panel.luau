local data = require("./data.luau")
local query = ""
local selected = 1
local render

local arrows = { Left = "←", Right = "→", Up = "↑", Down = "↓" }

local groups = {
  { name = "Apps", titles = { "Apps", "Screenshots", "Volume and brightness" } },
  { name = "Noctalia shell", titles = { "Noctalia shell", "Niri session" } },
  { name = "Windows", titles = { "Windows: basics", "Windows: sizing" } },
  { name = "Move around", titles = { "Focus and move", "Workspaces" } },
  { name = "Firefox tabs and tools", titles = { "Firefox: tabs", "Firefox: windows and tools" } },
  { name = "Firefox pages", titles = { "Firefox: pages" } },
  { name = "Alacritty", titles = { "Alacritty" } },
  { name = "Editor and files", titles = { "Neovim (leader is Space)", "Yazi (defaults, ~ shows all)", "Image viewer (imv)" } },
}

local byTitle = {}
for _, section in ipairs(data) do
  byTitle[section.title] = section
end

local function capStyle(part)
  if part == "Shift" or part == "Ctrl" then
    return "#1E6B66", "#FFFFFF"
  elseif part == "Alt" then
    return "primary", "on_primary"
  end
  return "surface_container_high", "on_surface"
end

local function matches(section, item)
  if query == "" then
    return true
  end
  local hay = string.lower(section.title .. " " .. item[1] .. " " .. item[2])
  return string.find(hay, string.lower(query), 1, true) ~= nil
end

local function caps(combo)
  local out = {}
  for part in string.gmatch(combo, "[^+]+") do
    local fill, textColor = capStyle(part)
    table.insert(out, ui.row({
      fill = fill,
      radius = 7,
      paddingH = 10,
      paddingV = 4,
      align = "center",
    }, {
      ui.label({ text = arrows[part] or part, fontSize = 15, fontWeight = "bold", color = textColor }),
    }))
  end
  return out
end

local function card(section, index, maxRows)
  local children = {
    ui.label({
      text = string.upper(section.title),
      fontSize = 15,
      fontWeight = "bold",
      color = "primary",
    }),
  }
  local shown, skipped = 0, 0
  for i, item in ipairs(section.items) do
    if matches(section, item) then
      if shown < maxRows then
        shown = shown + 1
        table.insert(children, ui.row({
          key = "r-" .. index .. "-" .. i,
          gap = 12,
          align = "center",
          paddingV = 3,
        }, {
          ui.label({
            text = item[1],
            fontSize = 16,
            fontWeight = "bold",
            color = "on_surface",
            flexGrow = 1,
            maxLines = 1,
          }),
          ui.row({ gap = 5, align = "center" }, caps(item[2])),
        }))
      else
        skipped = skipped + 1
      end
    end
  end
  if shown == 0 then
    return nil, 0, skipped
  end
  return ui.column({
    key = "c-" .. index,
    gap = 6,
    padding = 18,
    radius = 16,
    fill = "surface_container/0.8",
    border = "outline_variant",
    borderWidth = 1,
  }, children), shown, skipped
end

render = function()
  local searching = query ~= ""
  local sections = {}
  if searching then
    for _, section in ipairs(data) do
      table.insert(sections, section)
    end
  else
    for _, title in ipairs(groups[selected].titles) do
      if byTitle[title] then
        table.insert(sections, byTitle[title])
      end
    end
  end

  local remaining = searching and 22 or 1000
  local skippedTotal = 0
  local left, right = {}, {}
  local leftSize, rightSize = 0, 0
  for index, section in ipairs(sections) do
    local node, shown, skipped = card(section, index, remaining)
    skippedTotal = skippedTotal + skipped
    if node then
      remaining = remaining - shown
      if leftSize <= rightSize then
        table.insert(left, node)
        leftSize = leftSize + shown + 2
      else
        table.insert(right, node)
        rightSize = rightSize + shown + 2
      end
    end
  end

  local content
  if leftSize == 0 and rightSize == 0 then
    content = ui.label({ text = "No matches", fontSize = 18, fontWeight = "bold", color = "on_surface" })
  else
    local kids = {
      ui.row({ gap = 16, align = "start" }, {
        ui.column({ gap = 16, flexGrow = 1 }, left),
        ui.column({ gap = 16, flexGrow = 1 }, right),
      }),
    }
    if skippedTotal > 0 then
      table.insert(kids, ui.label({
        text = skippedTotal .. " more matches. Keep typing to narrow it down.",
        fontSize = 14,
        color = "on_surface/0.7",
      }))
    end
    content = ui.column({ gap = 12 }, kids)
  end

  local bodyChildren = {}
  if not searching then
    local side = {}
    for i, group in ipairs(groups) do
      table.insert(side, ui.button({
        key = "g-" .. i,
        text = group.name,
        variant = "ghost",
        contentAlign = "start",
        controlSize = "lg",
        fontSize = 16,
        selected = (i == selected),
        onClick = function()
          selected = i
          render()
        end,
      }))
    end
    table.insert(bodyChildren, ui.column({ gap = 4, width = 250 }, side))
  end
  table.insert(bodyChildren, ui.scroll({ flexGrow = 1, height = 680 }, { content }))

  panel.render(ui.column({ gap = 14, padding = 18 }, {
    ui.row({ align = "center", gap = 12 }, {
      ui.label({ text = "Keyboard shortcuts", fontSize = 26, fontWeight = "bold", color = "on_surface", flexGrow = 1 }),
      ui.input({
        key = "search",
        placeholder = "Search",
        focus = true,
        controlSize = "lg",
        fontSize = 16,
        width = 360,
        onChange = function(value)
          query = value
          render()
        end,
      }),
      ui.button({ glyph = "x", variant = "ghost", onClick = function() panel.close() end }),
    }),
    ui.row({ gap = 18, align = "start" }, bodyChildren),
  }))
end

function onOpen(context)
  query = ""
  render()
end

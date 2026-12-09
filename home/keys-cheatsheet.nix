{ ... }:
let
  base = ".local/share/noctalia/dev-plugins/keys";
in
{
  home.file."${base}/plugin.toml".text = ''
    id = "shaonishos/keys"
    name = "Keys"
    version = "1.0.0"
    plugin_api = 43
    author = "shaonishos"
    description = "Searchable, scrollable cheat sheet of every shortcut."

    [[panel]]
    id = "sheet"
    entry = "panel.luau"
    width = 1040
    height = 860
    placement = "floating"
    position = "center"
    keyboard_focus = "exclusive"
  '';

  home.file."${base}/data.luau".text = ''
    return {
      { title = "Apps", items = {
        { "Terminal (Alacritty)", "Mod+Return" },
        { "Firefox", "Mod+B" },
        { "Files (Nautilus)", "Mod+E" },
        { "Yazi in a terminal", "Mod+T" },
        { "Luciole", "Mod+Shift+L" },
        { "Discord", "Mod+C" },
        { "Volume control", "Mod+A" },
      } },
      { title = "Noctalia shell", items = {
        { "Launcher", "Mod+Space" },
        { "Control center", "Mod+S" },
        { "Settings", "Mod+Shift+Comma" },
        { "Clipboard history", "Mod+Shift+V" },
        { "Session menu", "Mod+P" },
        { "Lock screen", "Mod+Escape" },
        { "Switch window", "Alt+Tab" },
        { "Switch window (reverse)", "Alt+Shift+Tab" },
        { "Random wallpaper", "Mod+W" },
        { "Wallpaper picker", "Mod+Shift+W" },
        { "Switch theme", "Mod+Shift+T" },
        { "Night light", "Mod+N" },
        { "Open this sheet", "Mod+F2" },
      } },
      { title = "Screenshots", items = {
        { "Screenshot (choose area)", "Print" },
        { "Region (Noctalia)", "Mod+Shift+S" },
        { "Whole screen", "Ctrl+Print" },
        { "Window", "Alt+Print" },
      } },
      { title = "Volume and brightness", items = {
        { "Volume up", "Mod+Alt+Right" },
        { "Volume down", "Mod+Alt+Left" },
        { "Brightness up", "Mod+Alt+Up" },
        { "Brightness down", "Mod+Alt+Down" },
      } },
      { title = "Windows and columns", items = {
        { "Close window", "Mod+Q" },
        { "Toggle floating", "Mod+V" },
        { "Focus floating / tiling", "Mod+Ctrl+V" },
        { "Maximize column", "Mod+F" },
        { "Fullscreen", "Mod+Shift+F" },
        { "Expand column to fill", "Mod+Ctrl+F" },
        { "Center column", "Mod+M" },
        { "Overview", "Mod+O" },
        { "Cycle column width", "Mod+R" },
        { "Cycle window height", "Mod+Shift+R" },
        { "Reset window height", "Mod+Ctrl+R" },
        { "Column narrower", "Mod+Minus" },
        { "Column wider", "Mod+Equal" },
        { "Window shorter", "Mod+Shift+Minus" },
        { "Window taller", "Mod+Shift+Equal" },
        { "Pull window into column", "Mod+Comma" },
        { "Push window out of column", "Mod+Period" },
        { "Join left / right column", "Mod+BracketLeft" },
      } },
      { title = "Focus and move", items = {
        { "Focus left", "Mod+Left" },
        { "Focus right", "Mod+Right" },
        { "Focus up", "Mod+Up" },
        { "Focus down", "Mod+Down" },
        { "Focus (vim keys)", "Mod+H" },
        { "First column", "Mod+Home" },
        { "Last column", "Mod+End" },
        { "Move column left", "Mod+Ctrl+Left" },
        { "Move column right", "Mod+Ctrl+Right" },
        { "Move window up", "Mod+Ctrl+Up" },
        { "Move window down", "Mod+Ctrl+Down" },
        { "Move column to first", "Mod+Ctrl+Home" },
        { "Move column to last", "Mod+Ctrl+End" },
      } },
      { title = "Workspaces", items = {
        { "Go to workspace 1 to 9", "Mod+1-9" },
        { "Move column to workspace 1 to 9", "Mod+Ctrl+1-9" },
        { "Workspace up", "Mod+Page_Up" },
        { "Workspace down", "Mod+Page_Down" },
        { "Move column to workspace up", "Mod+Ctrl+Page_Up" },
        { "Move column to workspace down", "Mod+Ctrl+Page_Down" },
        { "Move workspace up", "Mod+Shift+Page_Up" },
        { "Move workspace down", "Mod+Shift+Page_Down" },
        { "Previous workspace", "Mod+Tab" },
        { "Scroll workspaces", "Mod+Wheel" },
        { "Scroll columns", "Mod+Shift+Wheel" },
      } },
      { title = "Niri session", items = {
        { "Niri's own hotkey overlay", "Mod+Shift+Slash" },
        { "Quit Niri", "Mod+Shift+E" },
        { "Quit Niri", "Ctrl+Alt+Delete" },
      } },
      { title = "Firefox", items = {
        { "Show address bar", "Top edge" },
        { "Show tab strip", "Left edge" },
        { "Expand / collapse vertical tabs", "Ctrl+Alt+Z" },
        { "New tab", "Ctrl+T" },
        { "Reopen closed tab", "Ctrl+Shift+T" },
        { "Close tab", "Ctrl+W" },
        { "New window", "Ctrl+N" },
        { "Private window", "Ctrl+Shift+P" },
        { "Focus address bar", "Ctrl+L" },
        { "Next tab", "Ctrl+Tab" },
        { "Previous tab", "Ctrl+Shift+Tab" },
        { "Tab 1 to 8", "Ctrl+1-8" },
        { "Last tab", "Ctrl+9" },
        { "Back", "Alt+Left" },
        { "Forward", "Alt+Right" },
        { "Reload", "Ctrl+R" },
        { "Find in page", "Ctrl+F" },
        { "Bookmark page", "Ctrl+D" },
        { "Zoom in", "Ctrl+Plus" },
        { "Zoom out", "Ctrl+Minus" },
        { "Reset zoom", "Ctrl+0" },
        { "Downloads", "Ctrl+Shift+Y" },
        { "Add-ons", "Ctrl+Shift+A" },
        { "Fullscreen", "F11" },
        { "Menu bar (temporary)", "Alt" },
        { "Clear history", "Ctrl+Shift+Delete" },
        { "Developer tools", "F12" },
      } },
      { title = "Alacritty", items = {
        { "Copy", "Ctrl+Shift+C" },
        { "Paste", "Ctrl+Shift+V" },
        { "Paste (alt)", "Shift+Insert" },
        { "Scroll line up", "Ctrl+Shift+K" },
        { "Scroll line down", "Ctrl+Shift+J" },
        { "Scroll page up", "Ctrl+Shift+PageUp" },
        { "Scroll page down", "Ctrl+Shift+PageDown" },
        { "Scroll to top", "Ctrl+Shift+Home" },
        { "Scroll to bottom", "Ctrl+Shift+End" },
        { "Bigger font", "Ctrl+Shift+=" },
        { "Smaller font", "Ctrl+Shift+Minus" },
        { "Reset font", "Ctrl+Shift+Backspace" },
        { "New window", "Ctrl+Shift+N" },
        { "Search", "Ctrl+Shift+Space" },
      } },
      { title = "Neovim (leader is Space)", items = {
        { "Find files", "Space+f+f" },
        { "Search text in project", "Space+f+g" },
        { "Open buffers", "Space+f+b" },
        { "File explorer (Oil)", "-" },
        { "Git (Neogit)", "Space+g+g" },
        { "Git diff view", "Space+g+d" },
        { "Format file", "Space+c+f" },
        { "Nix: statix fix", "Space+c+s" },
        { "Completion menu", "Ctrl+Space" },
        { "Confirm completion", "Enter" },
        { "Next / previous suggestion", "Tab" },
      } },
      { title = "Yazi (defaults, press ~ in Yazi for the full list)", items = {
        { "Move", "h" },
        { "Select", "Space" },
        { "Copy", "y" },
        { "Cut", "x" },
        { "Paste", "p" },
        { "Trash", "d" },
        { "Create", "a" },
        { "Rename", "r" },
        { "Show hidden files", "." },
        { "Quit", "q" },
      } },
      { title = "Image viewer (imv)", items = {
        { "Quit", "Escape" },
      } },
    }
  '';

  home.file."${base}/panel.luau".text = ''
    local data = require("./data.luau")
    local query = ""
    local render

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
        if part == "Mod" then
          part = "Super"
        end
        table.insert(out, ui.row({
          fill = "surface_container_high/0.9",
          radius = 6,
          paddingH = 7,
          paddingV = 2,
          align = "center",
        }, {
          ui.label({ text = part, fontSize = 12, fontWeight = "bold" }),
        }))
      end
      return out
    end

    local function card(section, index)
      local children = {
        ui.label({
          text = string.upper(section.title),
          fontSize = 12,
          fontWeight = "bold",
          color = "primary",
        }),
      }
      local count = 0
      for i, item in ipairs(section.items) do
        if matches(section, item) then
          count = count + 1
          table.insert(children, ui.row({
            key = "r-" .. index .. "-" .. i,
            gap = 10,
            align = "center",
            paddingV = 3,
          }, {
            ui.label({ text = item[1], fontSize = 13, flexGrow = 1, maxLines = 1 }),
            ui.row({ gap = 4, align = "center" }, caps(item[2])),
          }))
        end
      end
      if count == 0 then
        return nil, 0
      end
      return ui.column({
        key = "c-" .. index,
        gap = 4,
        padding = 14,
        radius = 14,
        fill = "surface_container/0.55",
      }, children), count
    end

    render = function()
      local left, right = {}, {}
      local leftSize, rightSize = 0, 0
      for index, section in ipairs(data) do
        local node, count = card(section, index)
        if node then
          if leftSize <= rightSize then
            table.insert(left, node)
            leftSize = leftSize + count + 2
          else
            table.insert(right, node)
            rightSize = rightSize + count + 2
          end
        end
      end

      local body
      if leftSize == 0 and rightSize == 0 then
        body = ui.label({ text = "No matches", fontSize = 14, color = "on_surface/0.6" })
      else
        body = ui.row({ gap = 14, align = "start" }, {
          ui.column({ gap = 14, flexGrow = 1 }, left),
          ui.column({ gap = 14, flexGrow = 1 }, right),
        })
      end

      panel.render(ui.column({ gap = 14, padding = 18 }, {
        ui.row({ align = "center", gap = 12 }, {
          ui.label({ text = "Keyboard shortcuts", fontSize = 20, fontWeight = "bold", flexGrow = 1 }),
          ui.input({
            key = "search",
            placeholder = "Search",
            focus = true,
            width = 320,
            onChange = function(value)
              query = value
              render()
            end,
          }),
          ui.button({ glyph = "x", variant = "ghost", onClick = function() panel.close() end }),
        }),
        ui.scroll({ flexGrow = 1 }, { body }),
      }))
    end

    function onOpen(context)
      query = ""
      render()
    end
  '';
}

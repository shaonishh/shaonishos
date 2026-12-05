{ username, pkgs, ... }:
let
  # Prints {"app_id": "..."} for the focused window under either compositor.
  activeappScript = pkgs.writeShellScriptBin "shaonishos-activeapp" ''
    if [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
      cls="$(/run/current-system/sw/bin/hyprctl activewindow -j 2>/dev/null | ${pkgs.jq}/bin/jq -r '.class // empty' 2>/dev/null || true)"
      printf '{"app_id": "%s"}\n' "$cls"
    else
      exec /run/current-system/sw/bin/niri msg --json focused-window
    fi
  '';
in
{
  # --- Plugin files: a real Noctalia plugin that shows the focused app's
  # app_id (e.g. "firefox"), never the window title, so it never leaks what
  # page/document you have open.

  home.file.".local/share/noctalia/dev-plugins/activeapp/plugin.toml".text = ''
    id = "shaonishos/activeapp"
    name = "Active App"
    version = "1.0.0"
    min_noctalia = "5.0.0"
    plugin_api = 3
    author = "shaonishos"
    description = "Shows the focused app's name as text in the bar."

    [[widget]]
    id = "app"
    entry = "widget.luau"
  '';

  home.file.".local/share/noctalia/dev-plugins/activeapp/widget.luau".text = ''
    noctalia.setUpdateInterval(200)

    local names = {
      firefox = "Firefox",
      alacritty = "Alacritty",
      imv = "Image Viewer",
      discord = "Discord",
      ["org.gnome.Nautilus"] = "Files",
      ["org.pulseaudio.pavucontrol"] = "Volume",
      ["org.pwmt.zathura"] = "Zathura",
      ["dev.noctalia.Noctalia"] = "Settings",
    }

    local function pretty(appId)
      if names[appId] then
        return names[appId]
      end
      local last = appId:match("([^%.]+)$") or appId
      return last:sub(1, 1):upper() .. last:sub(2)
    end

    function update()
      noctalia.runAsync("${activeappScript}/bin/shaonishos-activeapp", function(result)
        if result.exitCode ~= 0 then
          barWidget.setVisible(true)
          barWidget.setText("app error")
          return
        end
        local out = result.stdout or ""
        local appId = out:match('"app_id":%s*"([^"]*)"')
        if appId ~= nil and appId ~= "" then
          barWidget.setVisible(true)
          barWidget.setText(pretty(appId))
        else
          barWidget.setVisible(false)
        end
      end)
    end
  '';

  # --- Register the plugin source (the "enabled" list lives in noctalia.nix
  # - don't set it here too, or Nix will error on conflicting definitions)
  programs.noctalia.settings.plugins.source = [
    {
      name = "shaonishos-dev";
      kind = "path";
      location = "/home/${username}/.local/share/noctalia/dev-plugins";
      enabled = true;
    }
  ];

  # --- Bar widget: point it at the plugin's widget entry
  programs.noctalia.settings.widget.active_app = {
    type = "shaonishos/activeapp:app";
  };
}

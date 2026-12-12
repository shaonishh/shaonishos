{ palette, ... }:
let
  noctalia = cmd: ''spawn-sh "noctalia msg ${cmd}";'';
in
{
  xdg.configFile."niri/config.kdl".text = ''
      prefer-no-csd

        screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

        hotkey-overlay {
            skip-at-startup
        }

        input {
            keyboard {
                xkb {
                    layout "us"
                }
                repeat-delay 300
                repeat-rate 35
            }
            mouse {
                accel-profile "flat"
            }
            warp-mouse-to-focus
            focus-follows-mouse max-scroll-amount="25%"
        }

        cursor {
            xcursor-theme "shaonishos-helix"
            xcursor-size 48
            hide-when-typing
            hide-after-inactive-ms 5000
        }

     

           layout {
            gaps 8
            background-color "transparent"
            center-focused-column "never"
            default-column-width {
                proportion 0.5
            }
            preset-column-widths {
                proportion 0.33333
                proportion 0.5
                proportion 0.66667
                proportion 1.0
            }
            preset-window-heights {
                proportion 0.5
                proportion 1.0
            }
            focus-ring {
                off
            }
            border {
                width 4
                active-color "${palette.pink}"
                inactive-color "${palette.teal}"
                urgent-color "${palette.ink}"
            }
            shadow {
                off
            }
        }




       overview {
            workspace-shadow {
                off
            }
        }

        animations {
            slowdown 0.8
        }

        debug {
            honor-xdg-activation-with-invalid-serial
        }

        window-rule {
            match app-id="dev.noctalia.Noctalia"
            open-floating true
            default-column-width { fixed 1080; }
            default-window-height { fixed 920; }
        }

        window-rule {
            match app-id=r#"^firefox$"# title="^Picture-in-Picture$"
            open-floating true
        }

        window-rule {
        match title="^Speak$"
        open-floating true
    }

        window-rule {
            match app-id=r#"^pcmanfm$"#
            default-column-width {
                proportion 0.6
            }
        }

        window-rule {
            match app-id=r#"^discord$"#
            default-column-width {
                proportion 0.75
            }
        }

        window-rule {
            match app-id=r#"^org.pulseaudio.pavucontrol$"#
            open-floating true
        }
     
        window-rule {
            match app-id=r#"^imv"#
            open-floating true
            default-column-width { fixed 1100; }
            default-window-height { fixed 760; }
        }  

        blur {
            passes 2
            offset 3.0
            noise 0.02
            saturation 1.1
        }

        layer-rule {
            match namespace="^noctalia-wallpaper"
            place-within-backdrop true
        }

        
        layer-rule {
            match namespace="^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"
            background-effect {
                blur true
                xray false
            }
        }


        layer-rule {
            match namespace="noctalia-window-switcher"
            background-effect {
                blur true
                xray false
            }
        }

        spawn-at-startup "noctalia"

        binds {
            Mod+Shift+Slash { show-hotkey-overlay; }
            Mod+F1 { ${noctalia "panel-toggle kenn/keybind-cheatsheet:cheatsheet"} }
            Mod+F2 { ${noctalia "panel-toggle shaonishos/keys:sheet"} }

            Mod+Return { spawn "alacritty"; }
            Mod+B { spawn "firefox"; }
            Mod+E { spawn "nautilus"; }
            Mod+Shift+L { spawn "luciole"; }
    	Mod+C { spawn "discord"; }
            Mod+A { spawn "pavucontrol"; }
            Mod+T { spawn "alacritty" "-e" "yazi"; }

            Mod+G { spawn "speak" "primary"; }
            Mod+Shift+G { spawn "speak" "clipboard"; }
            Mod+Shift+Y { spawn "speak-ctl" "next"; }
            Mod+Ctrl+G { spawn "speak-ctl" "toggle"; }
            Mod+Alt+G { spawn "speak-ctl" "stop"; }
            Mod+Y { spawn "speak-ctl" "panel"; }

            Mod+Space { ${noctalia "panel-toggle launcher"} }
            Mod+S { ${noctalia "panel-toggle control-center"} }
            Mod+Shift+Comma { ${noctalia "settings-toggle"} }
            Mod+Shift+V { ${noctalia "panel-toggle clipboard"} }
            Mod+P { ${noctalia "panel-toggle session"} }
            Mod+Escape { ${noctalia "session lock"} }
            Alt+Tab { ${noctalia "window-switcher hold"} }
            Alt+Shift+Tab { ${noctalia "window-switcher hold reverse"} }

            Mod+W { ${noctalia "wallpaper-random"} }
            Mod+Shift+W { ${noctalia "panel-toggle wallpaper"} }
            Mod+Shift+T { spawn "shaonishos-theme"; }
            Mod+N { ${noctalia "nightlight-toggle"} }

            XF86AudioRaiseVolume allow-when-locked=true { ${noctalia "volume-up"} }
            XF86AudioLowerVolume allow-when-locked=true { ${noctalia "volume-down"} }
            XF86AudioMute allow-when-locked=true { ${noctalia "volume-mute"} }
            XF86AudioMicMute allow-when-locked=true { ${noctalia "mic-mute"} }
            XF86MonBrightnessUp allow-when-locked=true { ${noctalia "brightness-up"} }
            XF86MonBrightnessDown allow-when-locked=true { ${noctalia "brightness-down"} }
            Mod+Alt+Up { ${noctalia "brightness-up"} }
            Mod+Alt+Down { ${noctalia "brightness-down"} }
            Mod+Alt+Right { ${noctalia "volume-up"} }
            Mod+Alt+Left { ${noctalia "volume-down"} }

            Mod+Q { close-window; }
            Mod+V { toggle-window-floating; }
            Mod+Ctrl+V { switch-focus-between-floating-and-tiling; }

            Mod+Left { focus-column-left; }
            Mod+Right { focus-column-right; }
            Mod+Down { focus-window-or-workspace-down; }
            Mod+Up { focus-window-or-workspace-up; }
            Mod+H { focus-column-left; }
            Mod+L { focus-column-right; }
            Mod+J { focus-window-or-workspace-down; }
            Mod+K { focus-window-or-workspace-up; }

            Mod+Ctrl+Left { move-column-left; }
            Mod+Ctrl+Right { move-column-right; }
            Mod+Ctrl+Down { move-window-down-or-to-workspace-down; }
            Mod+Ctrl+Up { move-window-up-or-to-workspace-up; }
            Mod+Ctrl+H { move-column-left; }
            Mod+Ctrl+L { move-column-right; }
            Mod+Ctrl+J { move-window-down-or-to-workspace-down; }
            Mod+Ctrl+K { move-window-up-or-to-workspace-up; }

            Mod+Home { focus-column-first; }
            Mod+End { focus-column-last; }
            Mod+Ctrl+Home { move-column-to-first; }
            Mod+Ctrl+End { move-column-to-last; }

            Mod+Page_Down { focus-workspace-down; }
            Mod+Page_Up { focus-workspace-up; }
            Mod+Ctrl+Page_Down { move-column-to-workspace-down; }
            Mod+Ctrl+Page_Up { move-column-to-workspace-up; }
            Mod+Shift+Page_Down { move-workspace-down; }
            Mod+Shift+Page_Up { move-workspace-up; }
            Mod+Tab { focus-workspace-previous; }

            Mod+WheelScrollDown cooldown-ms=150 { focus-workspace-down; }
            Mod+WheelScrollUp cooldown-ms=150 { focus-workspace-up; }
            Mod+Shift+WheelScrollDown { focus-column-right; }
            Mod+Shift+WheelScrollUp { focus-column-left; }

            Mod+1 { focus-workspace 1; }
            Mod+2 { focus-workspace 2; }
            Mod+3 { focus-workspace 3; }
            Mod+4 { focus-workspace 4; }
            Mod+5 { focus-workspace 5; }
            Mod+6 { focus-workspace 6; }
            Mod+7 { focus-workspace 7; }
            Mod+8 { focus-workspace 8; }
            Mod+9 { focus-workspace 9; }
            Mod+Ctrl+1 { move-column-to-workspace 1; }
            Mod+Ctrl+2 { move-column-to-workspace 2; }
            Mod+Ctrl+3 { move-column-to-workspace 3; }
            Mod+Ctrl+4 { move-column-to-workspace 4; }
            Mod+Ctrl+5 { move-column-to-workspace 5; }
            Mod+Ctrl+6 { move-column-to-workspace 6; }
            Mod+Ctrl+7 { move-column-to-workspace 7; }
            Mod+Ctrl+8 { move-column-to-workspace 8; }
            Mod+Ctrl+9 { move-column-to-workspace 9; }

            Mod+BracketLeft { consume-or-expel-window-left; }
            Mod+BracketRight { consume-or-expel-window-right; }
            Mod+Comma { consume-window-into-column; }
            Mod+Period { expel-window-from-column; }

            Mod+R { switch-preset-column-width; }
            Mod+Shift+R { switch-preset-window-height; }
            Mod+Ctrl+R { reset-window-height; }
            Mod+F { maximize-column; }
            Mod+Shift+F { fullscreen-window; }
            Mod+Ctrl+F { expand-column-to-available-width; }
            Mod+M { center-column; }
            Mod+O { toggle-overview; }

            Mod+Minus { set-column-width "-10%"; }
            Mod+Equal { set-column-width "+10%"; }
            Mod+Shift+Minus { set-window-height "-10%"; }
            Mod+Shift+Equal { set-window-height "+10%"; }

            Print { screenshot; }
            Mod+Shift+S { spawn-sh "noctalia msg screenshot-region"; }
            Ctrl+Print { screenshot-screen; }
            Alt+Print { screenshot-window; }

            Mod+Shift+E { quit; }
            Ctrl+Alt+Delete { quit; }
        }
  '';
}

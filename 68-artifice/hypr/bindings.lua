-- Keybindings configuration
-- See https://wiki.hypr.land/Configuring/Basics/Binds/

local vars = require("vars")
local mainMod = "SUPER"
local appMod = "SUPER + CTRL + ALT"

-- Window Manager Bindings
hl.bind(mainMod .. " + W",       hl.dsp.window.close())                                      --Desc: Close Window
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.window.kill())                                       --Desc: Force Kill Window
hl.bind(mainMod .. " + V",       hl.dsp.window.float({ action = "toggle" }))                 --Desc: Toggle Floating
hl.bind(mainMod .. " + P",       hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pin({ action = "toggle" }))
hl.bind(mainMod .. " + J",       hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())                                              --Desc: Exit Hyprland
hl.bind(mainMod .. " + F",       hl.dsp.window.fullscreen())                                 --Desc: Toggle Fullscreen

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))


-- Move windows
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Mouse bindings
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { mouse = true })
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { mouse = true })

-- Workspace switching
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,       hl.dsp.window.move({ workspace = i }))
end

-- Special workspaces
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))                 --Desc: Toggle Magic Workspace
hl.bind(mainMod .. " + SHIFT + S",   hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + G",         hl.dsp.workspace.toggle_special("game"))                  --Desc: Toggle Game Workspace
hl.bind(mainMod .. " + SHIFT + G",   hl.dsp.window.move({ workspace = "special:game" }))

-- Multimedia keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Applications
hl.bind(mainMod .. " + RETURN",    hl.dsp.exec_cmd(vars.terminal))                           --Desc: Open Terminal
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(vars.fileManager))                        --Desc: Open File Manager
hl.bind(mainMod .. " + SHIFT + E",   hl.dsp.exec_cmd(vars.altFileManager))
hl.bind(mainMod .. " + SPACE",     hl.dsp.exec_cmd(vars.menu))                               --Desc: Open App Launcher
hl.bind(mainMod .. " + TAB",       hl.dsp.exec_cmd("qs --path ~/.config/quickshell/overview ipc call overview toggle")) --Desc: Toggle Overview
hl.bind(mainMod .. " + SHIFT + V",   hl.dsp.exec_cmd(vars.clipboard))                          --Desc: Open Clipboard Manager

-- Screenshots
hl.bind(mainMod .. " + HOME",      hl.dsp.exec_cmd('grim -g "$(slurp)" - | tee ~/Pictures/Screenshots/shot-$(date "+%Y%m%d-%H:%M:%S").png | wl-copy')) --Desc: Capture Region
hl.bind(mainMod .. " + CTRL + HOME", hl.dsp.exec_cmd('grim -g "$(slurp -o -r -c \'##ff0000ff\')" -t ppm - | satty --filename - --fullscreen --output-filename ~/Pictures/Screenshots/satty-$(date "+%Y%m%d-%H:%M:%S").png | wl-copy')) --Desc: Annotate Region

-- Utilities
hl.bind(mainMod .. " + C",         hl.dsp.exec_cmd("hyprpicker --autocopy --format=hex"))    --Desc: Color Picker
hl.bind("CTRL + F1",               hl.dsp.exec_cmd("hyprctl hyprsunset temperature -100"))   --Desc: Decrease Screen Temp
hl.bind("CTRL + F2",               hl.dsp.exec_cmd("hyprctl hyprsunset temperature +100"))   --Desc: Increase Screen Temp

-- App Mod Bindings
hl.bind(appMod .. " + SLASH",      hl.dsp.exec_cmd("bitwarden-desktop"))                     --Desc: Open Bitwarden
hl.bind(appMod .. " + D",          hl.dsp.exec_cmd("vesktop"))                               --Desc: Open Vesktop (Discord)
hl.bind(appMod .. " + B",          hl.dsp.exec_cmd(vars.browser))                            --Desc: Open Web Browser
hl.bind(appMod .. " + P",          hl.dsp.exec_cmd("plex-rich-presence"))
hl.bind(appMod .. " + Y",          hl.dsp.exec_cmd('launch-webapp "https://youtube.com"'))   --Desc: YouTube App
hl.bind(appMod .. " + M",          hl.dsp.exec_cmd('launch-webapp "https://music.youtube.com"')) --Desc: YouTube Music App
hl.bind(appMod .. " + A",          hl.dsp.exec_cmd('launch-webapp "https://chatgpt.com"'))   --Desc: ChatGPT App
hl.bind(appMod .. " + K",          hl.dsp.exec_cmd('launch-webapp "http://192.168.0.100:5000/login"'))
hl.bind(appMod .. " + T",          hl.dsp.exec_cmd(vars.terminal .. " -e btop"))             --Desc: Open System Monitor (btop)

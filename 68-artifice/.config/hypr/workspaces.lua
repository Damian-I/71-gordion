-- Workspace rules and initialization
-- See https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1" })
end

for i = 6, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1" })
end

-- Initialize workspaces on start
hl.on("hyprland.start", function()
    hl.dsp.focus({ workspace = 1 })
    hl.dsp.focus({ workspace = 6 })
end)

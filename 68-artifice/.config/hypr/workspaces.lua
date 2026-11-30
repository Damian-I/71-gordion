-- Workspace rules and initialization
-- See https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- DP-1 (main): 1-5, HDMI-A-1 (left): 6-9, DP-2 (right): 10
for i = 1, 5 do
	hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1" })
end

for i = 6, 9 do
	hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1" })
end

hl.workspace_rule({ workspace = "10", monitor = "DP-2" })

-- Initialize workspaces on start
hl.on("hyprland.start", function()
	hl.dsp.focus({ workspace = 10 })
	hl.dsp.focus({ workspace = 1 })
	hl.dsp.focus({ workspace = 6 })
end)

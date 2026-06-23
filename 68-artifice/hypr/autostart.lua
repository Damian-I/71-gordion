-- Autostart processes
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function()
	hl.exec_cmd("quickshell")
	hl.exec_cmd("qs --path ~/.config/quickshell/overview")
	hl.exec_cmd("hyprsunset")
	hl.exec_cmd("/usr/lib/xdg-desktop-portal --replace")
end)

-- Steam Games and gamescope rules

-- Gamescope windows
hl.window_rule({
	match = { class = "^gamescope$" },
	fullscreen = true,
	workspace = "special:game silent",
	idle_inhibit = "always",
})

-- Steam game windows
hl.window_rule({
	match = { initial_class = "^steam_app_\\d+$" },
	fullscreen = true,
	workspace = "special:game silent",
	idle_inhibit = "always",
})

-- Steam Big Picture Mode
hl.window_rule({
	match = { class = "^steam$", title = "^Steam Big Picture Mode$" },
	workspace = "special:game silent",
	idle_inhibit = "always",
})

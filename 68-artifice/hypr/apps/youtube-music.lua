-- YouTube Music rules
hl.window_rule({
    match = { class = "^(chrome-music\\.youtube\\.com__-Profile_4)$" },
    monitor = "HDMI-A-1",
    float = true,
    center = true,
    size = "1100 700",
})

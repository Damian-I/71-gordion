-- Terminal rules
hl.window_rule({
    match = { class = "kitty" },
    tag = "+terminal",
})

hl.window_rule({
    match = { class = "FloatingTerminal" },
    float = true,
    size = "1200 1000",
    center = true,
})

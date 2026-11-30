-- System and Workspace layout rules (Smart Gaps)

hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })

hl.window_rule({
    match = { workspace = "w[tv1]", float = false },
    border_size = 0,
    rounding = 0,
})

hl.window_rule({
    match = { workspace = "f[1]", float = false },
    border_size = 0,
    rounding = 0,
})

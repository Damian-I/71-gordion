-- Monitor configuration
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

hl.monitor({
    output    = "DP-1",
    mode      = "3440x1440@165",
    position  = "0x0",
    scale     = 1,
    transform = 0,
})

hl.monitor({
    output    = "HDMI-A-1",
    mode      = "1920x1080@60",
    position  = "1433x1440",
    scale     = 1,
    transform = 0,
})


-- Main Hyprland Lua configuration
-- https://wiki.hypr.land/Configuring/Start/

require("envs")       -- Environment variables and core settings
require("monitors")   -- Monitor layout
require("workspaces") -- Workspace rules and initialization
require("looknfeel")  -- Visuals, animations, and layouts
require("input")      -- Keyboard and mouse settings
require("bindings")   -- Keybindings and shortcuts
require("windows")    -- General window rules
require("apps")       -- App specific rules
require("autostart")  -- Launch processes on startup

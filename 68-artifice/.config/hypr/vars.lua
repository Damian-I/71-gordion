-- User variables
local vars = {}

vars.terminal = "kitty"
vars.fileManager = vars.terminal .. " -e yazi"
vars.menu = 'sh -c "quickshell ipc call launcher toggle"'
vars.clipboard = 'sh -c "quickshell ipc call clipboard toggle"'
vars.browser = "chromium"
vars.music = "plexamp-launcher"
vars.screenshot = 'sh -c "quickshell ipc call Screenshot activate"'
vars.colorPicker = 'sh -c "quickshell ipc call ColorPicker activate"'

return vars

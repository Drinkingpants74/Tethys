-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- External Files
require("/usr/share/Tethys/hypr/envs.lua")
require("/usr/share/Tethys/hypr/display.lua")
require("/usr/share/Tethys/hypr/keybinds.lua")
require("/usr/share/Tethys/hypr/clipboard.lua") -- MacOS Keybinds
require("/usr/share/Tethys/hypr/theme.lua")

-- Launch Quickshell
hl.on("hyprland.start", function()
    hl.exec_cmd("wl-clip-persist --clipboard regular")
    hl.exec_cmd("udiskie")
    hl.exec_cmd("/usr/share/Tethys/helpers/loadSettings.sh")
    hl.exec_cmd("qs -p /usr/share/Tethys/shell")
end)

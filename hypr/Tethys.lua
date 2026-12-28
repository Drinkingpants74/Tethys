-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

hl.env("GDK_SCALE", "2")

-- Launch Quickshell
hl.on("hyprland.start", function()
    hl.exec_cmd("wl-clip-persist --clipboard regular")
    hl.exec_cmd("/usr/share/Tethys/helpers/loadSettings.sh")
    hl.exec_cmd("qs -p /usr/share/Tethys/shell")
    hl.exec_cmd("hyprpaper")
end)

-- External Files
require("/usr/share/Tethys/hypr/display.lua")
require("/usr/share/Tethys/hypr/keybinds.lua")
require("/usr/share/Tethys/hypr/clipboard.lua") -- MacOS Keybinds
require("/usr/share/Tethys/hypr/theme.lua")

-- Helper Functions
function SetBlur(value)
    Blur = value
end

function GetBlur()
    return Blur
end

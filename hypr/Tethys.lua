-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Launch Quickshell
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -p /usr/share/Tethys/shell")
    hl.exec_cmd("hyprpaper")
end)

-- Global Variables
Blur = true

-- Blur the Panel
hl.layer_rule({ match = { namespace = "blurPanel" }, blur = false, ignore_alpha = 0.3 })

-- Custom Window Actions - Floating Windows for System Info & Monitor
hl.window_rule({ match = { initial_title = "fastfetch_about" }, float = true, center = true, size = { "monitor_w * 0.6", "monitor_h * 0.6"} })
hl.layer_rule({ match = { initial_title = "fastfetch_about" }, blur = true, ignore_alpha = 0.3 })
hl.window_rule({ match = { initial_title = "btop_about" }, float = true, center = true, size = { "monitor_w * 0.6", "monitor_h * 0.6"} })
hl.layer_rule({ match = { initial_title = "btop_about" }, blur = true, ignore_alpha = 0.3 })

-- hl.window_rule({ match = { namespace = "tethys.osd" }, float = true, center = true, size = { "monitor_w * 0.6", "monitor_h * 0.6"} })
-- hl.layer_rule({ match = { namespace = "tethys.osd" }, blur = true, ignore_alpha = 0.3 })

-- External Files

-- Real System
require("/usr/share/Tethys/hypr/keybinds.lua")
require("/usr/share/Tethys/hypr/clipboard.lua") -- MacOS Keybinds
require("/usr/share/Tethys/hypr/theme.lua")

-- Test System
-- require("/home/steve/Projects/Tethys/hypr/keybinds.lua")
-- require("/home/steve/Projects/Tethys/hypr/clipboard.lua") -- MacOS Keybinds
-- require("/home/steve/Projects/Tethys/hypr/theme.lua")

-- Helper Functions
function SetBlur(value)
    Blur = value
end

function GetBlur()
    return Blur
end

-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Launch Quickshell
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -p /usr/share/Tethys")
end)




-- Global Variables
Blur = true

-- set default path -- Rename to "Tethys"
dofile((os.getenv("TETHYS_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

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
require("/home/steve/Projects/Tethys/.config/hypr/keybinds.lua")


-- Helper Functions
function SetBlur(value)
    Blur = value
end

function GetBlur()
    return Blur
end

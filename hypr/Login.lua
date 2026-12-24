-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Launch Quickshell
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -p /usr/share/Tethys/login")
    -- hyprctl dispatch exit
end)

hl.config({
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        disable_hyperland_huiutils_check = true,
        background_color = "rgb(000000)"
    },

    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 0,
    }
})

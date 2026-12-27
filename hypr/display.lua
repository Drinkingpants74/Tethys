-- Display/Monitor Configuration
-- Reads per-monitor settings from ~/.config/tethys/monitors.conf
-- Survives Hyprland reloads because monitors are registered via the Lua API.
--
-- Format (one block per monitor):
--   MonSTART:
--   name (string)
--   position (string Ex: "0x0")
--   scale (float)
--   vrr (bool)
--   MonEND
--

local STATE_FILE = os.getenv("HOME") .. "/.config/tethys/monitors.conf"

-- Parse monitors.conf and register each monitor with hl.monitor()
local function load_monitors()
    local file = io.open(STATE_FILE, "r")
    if not file then
        -- If no config exists, try to auto-detect connected monitors
        local result = {}
        local io = require("io")
        local p = io.popen("hyprctl -j monitors", "r")
        if p then
            local json_str = p:read("*a")
            p:close()
            local json = require("json")
            local monitors = json.decode(json_str)
            if monitors then
                for _, m in ipairs(monitors) do
                    hl.monitor({
                        output = m["name"],
                        scale = m["scale"]
                    })
                end
            end
        end
        return
    end

    local lines = {}
    for line in file:lines() do
        table.insert(lines, line)
    end
    file:close()

    local in_block = false
    local current = {}

    for _, line in ipairs(lines) do
        local trimmed = line:match("^%s*(.-)%s*$")

        if trimmed == "MonSTART:" then
            in_block = true
            current = {}
        elseif trimmed == "MonEND" and in_block then
            if current.name and current.position and current.scale then
                local vrr = current.vrr == "true"
                hl.monitor({
                    output = current.name,
                    position = current.position,
                    scale = tonumber(current.scale),
                    vrr = vrr
                })
            end
            in_block = false
        elseif in_block and trimmed then
            if current.name == nil then
                current.name = trimmed
            elseif current.position == nil then
                current.position = trimmed
            elseif current.scale == nil then
                current.scale = trimmed
            elseif current.vrr == nil then
                current.vrr = trimmed
            end
        end
    end
end

load_monitors()
hl.exec_cmd("/usr/share/Tethys/helpers/displaySettings.sh")

-- Display/Monitor Configuration
-- Reads per-monitor settings from ~/.config/tethys/monitors.conf
-- Survives Hyprland reloads because monitors are registered via the Lua API.
--
-- Format (one block per monitor):
  -- MonSTART:
  -- name (string)
  -- position (string Ex: "0x0")
  -- scale (float)
  -- vrr (bool)
  -- hdr support (int)
  -- color mode (string)
  -- bit depth (int)
  -- MonEND

local STATE_FILE = os.getenv("HOME") .. "/.config/tethys/monitors.conf"

-- Parse monitors.conf and register each monitor with hl.monitor()
local function load_monitors()
    local file = io.open(STATE_FILE, "r")
    if not file then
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
            if current.name and current.position and current.scale and current.cm and current.bd then
                local vrr = current.vrr == "true"
                hl.monitor({
                    output = current.name,
                    position = current.position,
                    scale = tonumber(current.scale),
                    vrr = vrr,
                    supports_hdr = tonumber(current.hdr),
                    cm = current.cm,
                    bitdepth = tonumber(current.bd),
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
            elseif current.hdr == nil then
                current.hdr = trimmed
            elseif current.cm == nil then
                current.cm = trimmed
            elseif current.bd == nil then
                current.bd = trimmed
            end
        end
    end
end

load_monitors()

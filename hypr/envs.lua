-- Environment Variables

local function file_exists(path)
  local file = io.open(path)
  if file then
    file:close()
    return true
  end
  return false
end

local function get_config_env()
    if file_exists(os.getenv("HOME") .. ".config/tethys/config.json") then
        return os.getenv("HOME") .. ".config/tethys"
    else
        return "/usr/share/Tethys/extras"
    end
end


-- Main Config Path | To Fix
-- hl.env("TETHYS_CONFIG_PATH", get_config_env())
-- hl.env("XDG_CONFIG_HOME", os.getenv("HOME") .. ".config")
-- hl.env("XDG_STATE_HOME", os.getenv("HOME") .. ".local/state")

-- Force Wayland Usage
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("XDG_SESSION_TYPE", "wayland")

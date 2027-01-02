-- Editable Keybind File

-- bind = SUPER, Alt, A, exec: hyprctl clients -j | python3 -c "import sys, json; d = json.load(sys.stdin); print('open' if any(c['initialTitle']=='fastfetch_about' for c in d) else 'closed')"

-- Testing Keybind
hl.bind("Super + Alt + T", hl.dsp.global("TETHYS_SHELL:TEST"), { description = "Testing" })

-- Quick Launch/Dismiss Keybinds
hl.bind("Super + Comma", hl.dsp.global("TETHYS_SHELL:OpenSettings"), { description = "Settings" })
hl.bind("Super + Alt + A", hl.dsp.exec_raw("foot --title=tethys_info_float --hold -e fastfetch --config /usr/share/Tethys/extras/fastfetch.json"), { description = "System Info" })
hl.bind("Super + Alt + R", hl.dsp.exec_raw("foot --title=tethys_info_float --hold -e btop"), { description = "System Monitor" })
hl.bind("Super + Ctrl + Shift + H", hl.dsp.global("TETHYS_SHELL:HidePanel"), { description = "Hide Panel" })
hl.bind("Super + Ctrl + Shift + A", hl.dsp.exec_raw("/usr/share/Tethys/desktopFiles/pi-launcher.sh"), { description = "Pi Agent" })
hl.bind("Super + K", hl.dsp.global("TETHYS_SHELL:OpenKeybinds"), { description = "View Keybinds" })
hl.bind("Super + Shift + E", hl.dsp.global("TETHYS_SHELL:OpenEmojis"), { description = "Choose Emoji" })
hl.bind("Super + Shift + F", hl.dsp.exec_raw("luciole"))
hl.bind("Super + Shift + B", hl.dsp.exec_raw("brave-origin"))

-- Window Switching
hl.bind("Super + Tab", hl.dsp.window.cycle_next())
hl.bind("SUPER + LEFT", hl.dsp.focus({ direction = "l" }), { description = "Focus on left window" })
hl.bind("SUPER + RIGHT", hl.dsp.focus({ direction = "r" }), { description = "Focus on right window" })
hl.bind("SUPER + UP", hl.dsp.focus({ direction = "u" }), { description = "Focus on above window" })
hl.bind("SUPER + DOWN", hl.dsp.focus({ direction = "d" }), { description = "Focus on below window" })

hl.bind("SUPER + SHIFT + LEFT", hl.dsp.window.swap({ direction = "l" }), { description = "Swap window to the left" })
hl.bind("SUPER + SHIFT + RIGHT", hl.dsp.window.swap({ direction = "r" }), { description = "Swap window to the right" })
hl.bind("SUPER + SHIFT + UP", hl.dsp.window.swap({ direction = "u" }), { description = "Swap window up" })
hl.bind("SUPER + SHIFT + DOWN", hl.dsp.window.swap({ direction = "d" }), { description = "Swap window down" })

-- Workspace Switching
for id = 1, 10 do
  local key = tostring(id % 10)
  hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = id }), { description = "Switch to workspace " .. tostring(id) })
  hl.bind("SUPER + SHIFT + " .. key, function ()
      hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = true, window = "address:" .. hl.get_active_window().address }))
  end, { description = "Move window to workspace " .. tostring(id) })
  hl.bind("SUPER + SHIFT + ALT + " .. key, function ()
	hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = false, window = "address:" .. hl.get_active_window().address }))
  end, { description = "Move window silently to workspace " .. tostring(id) })
end


-- for id = 1, 10 do
--   local key = "code:" .. tostring(id + 9)
--   hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = id }), { description = "Switch to workspace " .. key })
--   hl.bind("SUPER + SHIFT + " .. key, function ()
--       hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = true, window = "address:" .. hl.get_active_window().address }))
--   end, { description = "Move window to workspace " .. key })
--   hl.bind("SUPER + SHIFT + ALT + " .. key, function ()
-- 	hl.dispatch(hl.dsp.window.move({ workspace = tostring(id), follow = false, window = "address:" .. hl.get_active_window().address }))
--   end, { description = "Move window silently to workspace " .. key })
-- end

-- MacOS Keybinds
-- Window Controls
hl.bind("Super + Q", hl.dsp.window.close(), { description = "Close Window" })
hl.bind("Super + W", hl.dsp.send_shortcut({ mods = "Ctrl", key = "W" }), { description = "Close Tab" })

-- App Controls
hl.bind("Super + S", hl.dsp.send_shortcut({ mods = "Ctrl", key = "S" }))
hl.bind("Super + R", hl.dsp.send_shortcut({ mods = "Ctrl", key = "R" }))
hl.bind("Super + T", hl.dsp.send_shortcut({ mods = "Ctrl", key = "T" }))
hl.bind("Super + B", hl.dsp.send_shortcut({ mods = "Ctrl", key = "B" }))
hl.bind("Super + F", hl.dsp.send_shortcut({ mods = "Ctrl", key = "F" }))
hl.bind("Super + O", hl.dsp.send_shortcut({ mods = "Ctrl", key = "O" }))
hl.bind("Super + Z", hl.dsp.send_shortcut({ mods = "Ctrl", key = "Z" }))
hl.bind("Super + Shift + Z", hl.dsp.send_shortcut({ mods = "Ctrl + Shift", key = "Z" }))
hl.bind("Super + Backspace", function()
    -- Shift+Home: select from cursor to beginning of line
    hl.dispatch(hl.dsp.send_key_state({ mods = "Shift", key = "Home", state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = "Shift", key = "Home", state = "up" }))
    end, { timeout = 50, type = "oneshot" })

    -- Backspace: delete the selected text
    hl.dispatch(hl.dsp.send_key_state({ mods = "", key = "Backspace", state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = "", key = "Backspace", state = "up" }))
    end, { timeout = 50, type = "oneshot" })
end, { description = "Delete Line" })

-- System Keybinds

-- Display Controls
hl.bind("XF86MonBrightnessUp", hl.dsp.global("TETHYS_SHELL:BrightnessUp"), { description = "Brightness Up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.global("TETHYS_SHELL:BrightnessDown"), { description = "Brightness Down" })
-- hl.bind("XF86KbdBrightnessUp")
-- hl.bind("XF86KbdBrightnessDown")
-- hl.bind("XF86ContrastAdjust")

-- Audio Controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.global("TETHYS_SHELL:VolumeUp"), { description = "Volume +" })
hl.bind("XF86AudioLowerVolume", hl.dsp.global("TETHYS_SHELL:VolumeDown"), { description = "Volume -" })
hl.bind("XF86AudioMute", hl.dsp.global("TETHYS_SHELL:VolumeMute"), { description = "Mute Volume" })

-- hl.bind("XF86AudioPlay")
-- hl.bind("XF86AudioStop")
-- hl.bind("XF86AudioPrev")
-- hl.bind("XF86AudioNext")
-- hl.bind("XF86AudioRecord")

-- Power Controls
hl.bind("XF86Poweroff", hl.dsp.global("TETHYS_SHELL:OpenPower"), { description = "Power Menu" })
hl.bind("XF86PowerDown", hl.dsp.global("TETHYS_SHELL:OpenPower"), { description = "Power Menu" })
hl.bind("XF86Standby", hl.dsp.global("TETHYS_SHELL:OpenPower"), { description = "Power Menu" })
hl.bind("XF86WakeUp", hl.dsp.global("TETHYS_SHELL:OpenPower"), { description = "Power Menu" })
hl.bind("XF86Hibernate", hl.dsp.global("TETHYS_SHELL:OpenPower"), { description = "Power Menu" })
hl.bind("XF86LogOff", hl.dsp.global("TETHYS_SHELL:OpenPower"), { description = "Power Menu" })
hl.bind("Super + Escape", hl.dsp.global("TETHYS_SHELL:OpenPower"), { description = "Power Menu" })

hl.bind("XF86ScreenSaver", hl.dsp.global("TETHYS_SHELL:LidClose"), { description = "Suspend System" }) -- Launch Screensaver
hl.bind("XF86Suspend", hl.dsp.global("TETHYS_SHELL:LidClose"), { description = "Suspend System" })



-- Hotkeys
hl.bind("XF86ZoomIn", hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))
-- hl.bind("XF86WWW") -- Launch Web Browser
-- hl.bind("XF86LaunchA") -- Chromebook Overview - Launch Overview/Expo when Built
-- hl.bind("XF86Explorer") -- Launch File Explorer
-- hl.bind("XF86Calculater")
-- hl.bind("XF86Sleep")
hl.bind("Ctrl + Alt + T", hl.dsp.exec_raw("foot"), { description = "Foot (Terminal)" })
hl.bind("XF86Terminal", hl.dsp.exec_raw("foot"), { description = "Foot (Terminal)" })
-- hl.bind("XF86Bluetooth")
-- hl.bind("XF86WLAN")
-- hl.bind("XF86TouchpadToggle")
-- hl.bind("XF86TouchpadOn")
-- hl.bind("XF86TouchpadOff")
hl.bind("Super + Space", hl.dsp.global("TETHYS_SHELL:OpenLauncher"), { description = "App Launcher" })
hl.bind("XF86Start", hl.dsp.global("TETHYS_SHELL:OpenLauncher"), { description = "App Launcher" }) -- Launch App Launcher
hl.bind("XF86Search", hl.dsp.global("TETHYS_SHELL:OpenLauncher"), { description = "App Launcher" }) -- Launch App Launcher



-- XF86 Keys (Not All Used)
-- hl.bind("XF86HomePage")
-- hl.bind("XF86Mail")
-- hl.bind("XF86Memo")
-- hl.bind("XF86ToDoList")
-- hl.bind("XF86Calendar")
-- hl.bind("XF86RockerUp")
-- hl.bind("XF86RockerDown")
-- hl.bind("XF86RockerEnter")
-- hl.bind("XF86Stop")
-- hl.bind("XF86Eject")
-- hl.bind("XF86Favorites")
-- hl.bind("XF86AudioPause")
-- hl.bind("XF86AudioMedia")
-- hl.bind("XF86MyComputer")
-- hl.bind("XF86VendorHome")
-- hl.bind("XF86LightBulb")
-- hl.bind("XF86Shop")
-- hl.bind("XF86History")
-- hl.bind("XF86OpenURL")
-- hl.bind("XF86AddFavorite")
-- hl.bind("XF86HotLinks")
-- hl.bind("XF86BrightnessAdjust")
-- hl.bind("XF86Finance")
-- hl.bind("XF86Community")
-- hl.bind("XF86AudioRewind")
-- hl.bind("XF86BackForward")
-- hl.bind("XF86Launch0")
-- hl.bind("XF86Launch1")
-- hl.bind("XF86Launch2")
-- hl.bind("XF86Launch3")
-- hl.bind("XF86Launch4")
-- hl.bind("XF86Launch5")
-- hl.bind("XF86Launch6")
-- hl.bind("XF86Launch7")
-- hl.bind("XF86Launch8")
-- hl.bind("XF86Launch9")
-- hl.bind("XF86LaunchB")
-- hl.bind("XF86LaunchC")
-- hl.bind("XF86LaunchD")
-- hl.bind("XF86LaunchE")
-- hl.bind("XF86LaunchF")
-- hl.bind("XF86ApplicationLeft")
-- hl.bind("XF86ApplicationRight")
-- hl.bind("XF86Book")
-- hl.bind("XF86CD")
-- hl.bind("XF86Clear")
-- hl.bind("XF86Close")
-- hl.bind("XF86Copy")
-- hl.bind("XF86Cut")
-- hl.bind("XF86Display")
-- hl.bind("XF86DOS")
-- hl.bind("XF86Documents")
-- hl.bind("XF86Excel")
-- hl.bind("XF86Game")
-- hl.bind("XF86Go")
-- hl.bind("XF86iTouch")
-- hl.bind("XF86Market")
-- hl.bind("XF86Meeting")
-- hl.bind("XF86MenuKB")
-- hl.bind("XF86MenuPB")
-- hl.bind("XF86MySites")
-- hl.bind("XF86New")
-- hl.bind("XF86News")
-- hl.bind("XF86OfficeHome")
-- hl.bind("XF86Open")
-- hl.bind("XF86Option")
-- hl.bind("XF86Paste")
-- hl.bind("XF86Phone")
-- hl.bind("XF86Q")
-- hl.bind("XF86Reply")
-- hl.bind("XF86Reload")
-- hl.bind("XF86RotateWindows")
-- hl.bind("XF86RotationPB")
-- hl.bind("XF86RotationKB")
-- hl.bind("XF86Save")
-- hl.bind("XF86ScrollUp")
-- hl.bind("XF86ScrollDown")
-- hl.bind("XF86ScrollClick")
-- hl.bind("XF86Send")
-- hl.bind("XF86Spell")
-- hl.bind("XF86SplitScreen")
-- hl.bind("XF86Support")
-- hl.bind("XF86TaskPane")
-- hl.bind("XF86Tools")
-- hl.bind("XF86Travel")
-- hl.bind("XF86UserPB")
-- hl.bind("XF86User1KB")
-- hl.bind("XF86User2KB")
-- hl.bind("XF86Video")
-- hl.bind("XF86WheelButton")
-- hl.bind("XF86Word")
-- hl.bind("XF86Xfer")
-- hl.bind("XF86ZoomOut")
-- hl.bind("XF86Away")
-- hl.bind("XF86Messenger")
-- hl.bind("XF86WebCam")
-- hl.bind("XF86MailForward")
-- hl.bind("XF86Pictures")
-- hl.bind("XF86Music")
-- hl.bind("XF86Battery")
-- hl.bind("XF86UWB")
-- hl.bind("XF86AudioForward")
-- hl.bind("XF86AudioRepeat")
-- hl.bind("XF86AudioRandomPlay")
-- hl.bind("XF86Subtitle")
-- hl.bind("XF86AudioCycleTrack")
-- hl.bind("XF86CycleAngle")
-- hl.bind("XF86FrameBack")
-- hl.bind("XF86FrameForward")
-- hl.bind("XF86Time")
-- hl.bind("XF86Select")
-- hl.bind("XF86View")
-- hl.bind("XF86TopMenu")
-- hl.bind("XF86Red")
-- hl.bind("XF86Green")
-- hl.bind("XF86Yellow")
-- hl.bind("XF86Blue")
-- hl.bind("XF86Switch_VT_1")
-- hl.bind("XF86Switch_VT_2")
-- hl.bind("XF86Switch_VT_3")
-- hl.bind("XF86Switch_VT_4")
-- hl.bind("XF86Switch_VT_5")
-- hl.bind("XF86Switch_VT_6")
-- hl.bind("XF86Switch_VT_7")
-- hl.bind("XF86Switch_VT_8")
-- hl.bind("XF86Switch_VT_9")
-- hl.bind("XF86Switch_VT_10")
-- hl.bind("XF86Switch_VT_11")
-- hl.bind("XF86Switch_VT_12")
-- hl.bind("XF86Ungrab")
-- hl.bind("XF86ClearGrab")
-- hl.bind("XF86Next_VMode")
-- hl.bind("XF86Prev_VMode")
-- hl.bind("XF86LogWindowTree")
-- hl.bind("XF86LogGrabInfo")



-- Laptop Lid Actions
hl.bind("switch:on:Lid Switch", hl.dsp.global("TETHYS_SHELL:LidClose"), { description = "Lid Close" })
hl.bind("switch:off:Lid Switch", hl.dsp.global("TETHYS_SHELL:LidOpen"), { description = "Lid Open" })
-- ChromeBooks
hl.bind("switch:on:cros_ec_buttons", hl.dsp.global("TETHYS_SHELL:LidClose"))
hl.bind("switch:off:cros_ec_buttons", hl.dsp.global("TETHYS_SHELL:LidOpen"))
-- Apple Devices
hl.bind("switch:on:Apple SMC power/lid events", hl.dsp.global("TETHYS_SHELL:LidClose"))
hl.bind("switch:off:Apple SMC power/lid events", hl.dsp.global("TETHYS_SHELL:LidOpen"))
-- Snapdragon Devices
hl.bind("switch:on:gpio-keys", hl.dsp.global("TETHYS_SHELL:LidClose"))
hl.bind("switch:off:gpio-keys", hl.dsp.global("TETHYS_SHELL:LidOpen"))

-- Gestures
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })


-- Input
hl.config({
  input = {
--     -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt.
--     kb_layout = "us,dk,eu",
--     kb_options = "omarchy:shift_caps_compose,grp:alts_toggle",
--
--     -- Use a specific keyboard variant if needed (e.g. intl for international keyboards).
--     kb_variant = "intl",

--     -- Increase sensitivity for mouse/trackpad (default: 0).
--     sensitivity = 0.35,

     touchpad = {
       -- Use natural (inverse) scrolling.
       natural_scroll = true,
--
       -- Use two-finger clicks for right-click instead of lower-right corner.
       clickfinger_behavior = true,

--       -- Control the speed of your scrolling.
--       scroll_factor = 0.4,

      -- Enable the touchpad while typing
      disable_while_typing = false,
     },
   },
 })

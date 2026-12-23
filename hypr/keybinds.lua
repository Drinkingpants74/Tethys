-- Editable Keybind File

-- bind = SUPER, Alt, A, exec: hyprctl clients -j | python3 -c "import sys, json; d = json.load(sys.stdin); print('open' if any(c['initialTitle']=='fastfetch_about' for c in d) else 'closed')"

-- Testing Keybind
hl.bind("Super + Alt + T", hl.dsp.global("TETHYS_SHELL:TEST"), "Testing")

-- Window Controls
hl.bind("Super + Q", hl.dsp.window.close())
hl.bind("Super + W", hl.dsp.send_shortcut({ mods = "Ctrl", key = "W" }))

-- Quick Launch/Dismiss Keybinds
hl.bind("Super + Space", hl.dsp.global("TETHYS_SHELL:OpenLauncher"), "App Launcher") -- Move to Space
hl.bind("Super + Comma", hl.dsp.global("TETHYS_SHELL:OpenSettings"), "Settings")
hl.bind("XF86Poweroff", hl.dsp.global("TETHYS_SHELL:OpenPower"), "Power Menu")
hl.bind("Ctrl + Alt + T", hl.dsp.exec_raw("foot"), "Foot (Terminal)")
hl.bind("Super + Alt + A", hl.dsp.exec_raw("foot --title=fastfetch_about --hold -e fastfetch"), "System Info")
hl.bind("Super + Alt + R", hl.dsp.exec_raw("foot --title=btop_about --hold -e btop"), "System Monitor")

-- To Add:

-- MacOS Keybinds
hl.bind("Super + S", hl.dsp.send_shortcut({ mods = "Ctrl", key = "S" }))
-- System Keybinds

-- Display Controls
hl.bind("XF86MonBrightnessUp", hl.dsp.global("TETHYS_SHELL:BrightnessUp"), "Brightness Up")
hl.bind("XF86MonBrightnessDown", hl.dsp.global("TETHYS_SHELL:BrightnessDown"), "Brightness Down")
-- hl.bind("XF86KbdBrightnessUp")
-- hl.bind("XF86KbdBrightnessDown")
-- hl.bind("XF86ContrastAdjust")

-- Audio Controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.global("TETHYS_SHELL:VolumeUp"), "Volume +")
hl.bind("XF86AudioLowerVolume", hl.dsp.global("TETHYS_SHELL:VolumeDown"), "Volume -")
hl.bind("XF86AudioMute", hl.dsp.global("TETHYS_SHELL:VolumeMute"), "Mute Volume")
-- hl.bind("XF86AudioPlay")
-- hl.bind("XF86AudioStop")
-- hl.bind("XF86AudioPrev")
-- hl.bind("XF86AudioNext")
-- hl.bind("XF86AudioRecord")

-- Hotkeys
-- hl.bind("XF86PowerDown")
-- hl.bind("XF86Standby")
-- hl.bind("XF86HomePage")
-- hl.bind("XF86Mail")
-- hl.bind("XF86Start")
-- hl.bind("XF86Search")
-- hl.bind("XF86Calculator")
-- hl.bind("XF86Memo")
-- hl.bind("XF86ToDoList")
-- hl.bind("XF86Calendar")
-- hl.bind("XF86Back", hl.dsp.ke)
-- hl.bind("XF86Forward")
hl.bind("XF86Refresh", hl.dsp.send_shortcut({ mods = "", key = "F5" }))

-- hl.bind("XF86RockerUp")
-- hl.bind("XF86RockerDown")
-- hl.bind("XF86RockerEnter")
-- hl.bind("XF86Stop")

-- hl.bind("XF86WakeUp")
-- hl.bind("XF86Eject")
-- hl.bind("XF86ScreenSaver")
-- hl.bind("XF86WWW")
-- hl.bind("XF86Sleep")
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
-- hl.bind("XF86LaunchA") -- Chromebook Overview - Launch Overview/Expo when Built
-- hl.bind("XF86LaunchB")
-- hl.bind("XF86LaunchC")
-- hl.bind("XF86LaunchD")
-- hl.bind("XF86LaunchE")
-- hl.bind("XF86LaunchF")
-- hl.bind("XF86ApplicationLeft")
-- hl.bind("XF86ApplicationRight")
-- hl.bind("XF86Book")
-- hl.bind("XF86CD")
-- hl.bind("XF86Calculater")
-- hl.bind("XF86Clear")
-- hl.bind("XF86Close")
-- hl.bind("XF86Copy")
-- hl.bind("XF86Cut")
-- hl.bind("XF86Display")
-- hl.bind("XF86DOS")
-- hl.bind("XF86Documents")
-- hl.bind("XF86Excel")
-- hl.bind("XF86Explorer")
-- hl.bind("XF86Game")
-- hl.bind("XF86Go")
-- hl.bind("XF86iTouch")
-- hl.bind("XF86LogOff")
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
-- hl.bind("XF86Terminal")
-- hl.bind("XF86Tools")
-- hl.bind("XF86Travel")
-- hl.bind("XF86UserPB")
-- hl.bind("XF86User1KB")
-- hl.bind("XF86User2KB")
-- hl.bind("XF86Video")
-- hl.bind("XF86WheelButton")
-- hl.bind("XF86Word")
-- hl.bind("XF86Xfer")
hl.bind("XF86ZoomIn", hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))
-- hl.bind("XF86ZoomOut")
-- hl.bind("XF86Away")
-- hl.bind("XF86Messenger")
-- hl.bind("XF86WebCam")
-- hl.bind("XF86MailForward")
-- hl.bind("XF86Pictures")
-- hl.bind("XF86Music")
-- hl.bind("XF86Battery")
-- hl.bind("XF86Bluetooth")
-- hl.bind("XF86WLAN")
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
-- hl.bind("XF86Suspend")
-- hl.bind("XF86Hibernate")
-- hl.bind("XF86TouchpadToggle")
-- hl.bind("XF86TouchpadOn")
-- hl.bind("XF86TouchpadOff")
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


-- ChromeOS EC laptops (Googlebooks, Chromebooks) report their lid through cros_ec_buttons.
hl.bind("switch:on:cros_ec_buttons", hl.dsp.global("TETHYS_SHELL:LidClose"), "Lid Close")
hl.bind("switch:off:cros_ec_buttons", hl.dsp.global("TETHYS_SHELL:LidOpen"), "Lid Open")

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

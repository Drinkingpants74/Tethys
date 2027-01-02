import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

import qs.Universe
import qs.Widgets
import qs.Apps.AppLauncher
import qs.Apps.BatteryIcon
import qs.Apps.Keybinds
import qs.Apps.Settings
import qs.Apps.ScreenSaver
import qs.Apps.Polkit
import qs.Apps.OSD
import qs.Apps.Audio
import qs.Apps.Notifications


ShellRoot {
    id: shell

    FileView {
        id: configFile
        path: Quickshell.env("HOME") + "/.config/tethys/config.json"
        // preload: true
        blockLoading: true
        watchChanges: true
        blockWrites: false
        onLoaded: Theme.onConfigLoaded(configFile.text())
        onLoadFailed: Theme.onConfigFailed()
        onFileChanged: {
            configFile.reload()
	        Hyprland.dispatch('hl.dsp.exec_raw "/usr/share/Tethys/helpers/updateShell.sh"')
        }
        // onSaved: configFile.reload()
    }

    Loader {
        id: loader_panel
        source: "Apps/Panel/Panel.qml"
        active: Theme.configReady

        FileView {
            id: themeFile
            path: "/usr/share/Tethys/theme/Available/" + Theme.config.settings.theme + ".json"
            blockLoading: true
            watchChanges: true
            onLoaded: Theme.onThemeLoaded(themeFile.text())
            onLoadFailed: Theme.onThemeFailed()
            onFileChanged: themeFile.reload()
        }

        Component.onCompleted: {
            Theme.configLoaded.connect(function() {
                loader_panel.active = false
                Qt.callLater(function() {
                    loader_panel.active = true
                })
            })
        }
    }

    // IdleHandler — handles idle detection, screen saver, and PAM-based lock/unlock
    Connections { target: IdleHandler }

    // Polkit Detector
    Connections {
        target: PolkitService

        function onGetIsActive(active) {
            if (active) {
                if (!loader_Pass.active) {
                    loader_Pass.active = true
                    Qt.callLater(function() {
                        loader_Pass.item.set_service("POL")
                    })
                }
            } else {
                loader_Pass.active = false
            }
        }

        // function onGetResponseRequired(responseRequired) {
        //     if (responseRequired && !loader_Pass.active) {
        //         loader_Pass.active = true
        //         Qt.callLater(function() {
        //             loader_Pass.item.show()
        //             loader_Pass.item.set_service("POL")
        //         })
        //     }
        // }

        function onAuthenticated() {
            if (loader_Pass.item) {
                loader_Pass.active = false
            }
        }
        //
        // function onFailed(reason) {
        //     if (loader_Pass.item) {
        //         loader_Pass.item.hide()
        //         loader_Pass.item.set_service("none")
        //         loader_Pass.active = false
        //     }
        // }
    }

    // Pam Detector
    Connections {
        target: PAMService

        function onStart() {
            if (!loader_Pass.active) {
                loader_Pass.active = true
            }
        }
        function onStop() {
            if (loader_Pass.active) {
                loader_Pass.active = false
            }
        }

        function onAuthenticated() {
            if (loader_Pass.active) {
                loader_Pass.active = false
            }
        }
        function onFailed(reason) {
            console.log("[AUTH] PAM Failed: ", reason)
            // if (loader_Pass.item) {
            //     loader_Pass.item.hide()
            //     loader_Pass.item.set_service("none")
            // }
        }
    }


    // App Launcher — loaded on demand, destroyed when hidden
    Loader {
        id: loader_AppLauncher
        active: false
        source: "Apps/AppLauncher/Launcher.qml"

        onActiveChanged: {
            if (active && item) {
                item.show()
            }
        }

        Connections {
            target: loader_AppLauncher.item
            function onAppLaunchRequested(entry) {
                console.log("[Launcher] Launch requested:", JSON.stringify(entry))
                var desktopEntry = DesktopEntries.byId(entry.id)
                console.log("[Launcher] DesktopEntry for id '" + entry.id + "':", desktopEntry)
                if (desktopEntry) {
                    console.log("[Launcher] Exec:", desktopEntry.execString)
                    console.log("[Launcher] Command (parsed):", desktopEntry.command)
                    console.log("[Launcher] runInTerminal:", desktopEntry.runInTerminal)
                    console.log("[Launcher] workingDirectory:", desktopEntry.workingDirectory)
                    console.log("[Launcher] desktopEntry path:", desktopEntry.path)
                    try {
                        desktopEntry.execute()
                        console.log("[Launcher] execute() returned OK")
                    } catch (e) {
                        console.log("[Launcher] execute() threw:", e)
                    }
                } else {
                    console.log("[Launcher] No desktop entry found for id:", entry.id)
                }
                loader_AppLauncher.active = false
            }
            function onHideRequested() {
                loader_AppLauncher.active = false
            }
        }
    }

    // Settings — loaded on demand, destroyed when hidden
    Loader {
        id: loader_SettingsWindow
        active: false
        source: "Apps/Settings/Settings.qml"
    }

    // Power Menu — loaded on demand, destroyed when hidden
    Loader {
        id: loader_PowerMenu
        active: false
        source: "Apps/BatteryIcon/PowerMenu.qml"
    }

    // OSD — loaded on first open, stays resident (lightweight, auto-hides)
    Loader {
        id: loader_OSD
        active: false
        source: "Apps/OSD/OSD.qml"
    }

    // Password Prompt
    Loader {
        id: loader_Pass
        active: false
        source: "Apps/Polkit/Password.qml"
    }

    // Login Screen
    Loader {
        id: loader_Login
        active: false
        source: "Apps/Login/Login.qml"
    }

    // Keybind Popup
    Loader {
        id: loader_Keybinds
        active: false
        source: "Apps/Keybinds/Keybinds.qml"
    }

    // Emoji Popup
    Loader {
        id: loader_Emojis
        active: false
        source: "Apps/Emoji/Emoji.qml"
    }

    // Notifications — NotificationManager displays them automatically
    // via Repeater(activeNotifications). No Loader needed.
    Connections { target: NotificationManager }



    // Global Functions
    function save_to_config() {
        let json = JSON.stringify(Theme.config, null, 2)
        configFile.setText(json)
        Theme.onConfigLoaded(json)
        // configFile.reload()
    }

    // Global Shell Shortcuts

    // Test Shortcut — fires a test notification
    GlobalShortcut {
        name: "TEST"
        appid: "TETHYS_SHELL"
        description: "Used to Test"
        // onPressed: { loader_Login.active = true }
    }

    // App Launcher
    GlobalShortcut {
        name: "OpenLauncher"
        appid: "TETHYS_SHELL"
        description: "Opens App Launcher"
        onPressed: function() { loader_AppLauncher.active = !loader_AppLauncher.active }
    }

    // Settings
    GlobalShortcut {
        name: "OpenSettings"
        appid: "TETHYS_SHELL"
        description: "Opens Settings App"
        onPressed: function() { loader_SettingsWindow.active = !loader_SettingsWindow.active }
    }

    // Power Menu
    GlobalShortcut {
        name: "OpenPower"
        appid: "TETHYS_SHELL"
        description: "Opens PowerMenu"
        onPressed: function() { loader_PowerMenu.active = !loader_PowerMenu.active }
    }

    // Keybind Viewer
    GlobalShortcut {
        name: "OpenKeybinds"
        appid: "TETHYS_SHELL"
        description: "Opens Keybind Viewer"
        onPressed: function() { loader_Keybinds.active = !loader_Keybinds.active }
    }

    // Emoji Picker
    GlobalShortcut {
        name: "OpenEmojis"
        appid: "TETHYS_SHELL"
        description: "Opens Emoji Picker"
        onPressed: function() { loader_Emojis.active = !loader_Emojis.active }
    }


    // OSD Signals
    Connections { target: BrightnessService }
    Connections { target: AudioService }

    // Check if OSD is active before firing
    function is_OSD_active() {
        if (!loader_OSD.active) {
            loader_OSD.active = true
            return false  // loader just activated, OSD hasn't shown yet
        }
        return true  // OSD already loaded
    }

    // Brightness Contols
    GlobalShortcut {
        name: "BrightnessUp"
        appid: "TETHYS_SHELL"
        description: "Increase brightness"
        onPressed: function() {
            shell.is_OSD_active()
            BrightnessService.increaseBrightness()
        }
    }

    GlobalShortcut {
        name: "BrightnessDown"
        appid: "TETHYS_SHELL"
        description: "Decrease brightness"
        onPressed: function() {
            shell.is_OSD_active()
            BrightnessService.decreaseBrightness()
        }
    }


    // Volume Controls
    GlobalShortcut {
        name: "VolumeUp"
        appid: "TETHYS_SHELL"
        description: "Increase volume"
        onPressed: function() {
            shell.is_OSD_active()
            AudioService.audio_increase()
        }
    }

    GlobalShortcut {
        name: "VolumeDown"
        appid: "TETHYS_SHELL"
        description: "Decrease volume"
        onPressed: function() {
            shell.is_OSD_active()
            AudioService.audio_decrease()
        }
    }

    GlobalShortcut {
        name: "VolumeMute"
        appid: "TETHYS_SHELL"
        description: "Mute volume"
        onPressed: function() {
            shell.is_OSD_active()
            AudioService.audio_muted()
        }
    }


    // Lid Close
    GlobalShortcut {
        name: "LidClose"
        appid: "TETHYS_SHELL"
        description: "Lid Closed"
        onPressed: function() {
            IdleHandler.lid_closed()
        }
    }

    GlobalShortcut {
        name: "LidOpen"
        appid: "TETHYS_SHELL"
        description: "Lid Closed"
        onPressed: function() {
            IdleHandler.lid_opened()
        }
    }

    // Hide Panel
    GlobalShortcut {
        name: "HidePanel"
        appid: "TETHYS_SHELL"
        description: "Hide Panel"
        onPressed: function() {
            console.log("HIDING PANEL")
            loader_panel.item.visible = !loader_panel.item.visible
        }
    }
}

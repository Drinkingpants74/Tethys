import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io

import qs.Universe
import qs.Widgets
import qs.Apps.AppLauncher
import qs.Apps.BatteryIcon
import qs.Apps.IdleScreen
import qs.Apps.Keybinds
import qs.Apps.Settings
import qs.Apps.ScreenSaver
import qs.Apps.Polkit
import qs.Apps.OSD
import qs.Apps.Audio


import "Universe/ThemeLogic.js" as ThemeLogic

ShellRoot {
    id: shell

    FileView {
        id: configFile
        path: Quickshell.shellDir + "/config.json"
        // preload: true
        blockLoading: true
        watchChanges: true
        blockWrites: true
        onLoaded: Theme.onConfigLoaded(configFile.text())
        onLoadFailed: Theme.onConfigFailed()
        onFileChanged: configFile.reload()
        // onSaved: configFile.reload()
    }

    Loader {
        id: loader_panel
        source: "Apps/Panel/Panel.qml"
        active: Theme.configReady

        FileView {
            id: themeFile
            path: Quickshell.shellDir + "/themes/" + Theme.config.settings.theme + ".json"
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


    // Always Available Popups
    LazyLoader {
        id: loader_AppLauncher
        loading: true

        Launcher {
            id: appLauncher
            WlrLayershell.namespace: "blurPanel"

            onAppLaunchRequested: function(entry) {
                // entry is a model item {id, name, icon, exec}
                var desktopEntry = DesktopEntries.byId(entry.id)
                if (desktopEntry) {
                    desktopEntry.execute()
                }
                appLauncher.hide()
            }
        }
    }

    LazyLoader {
        id: loader_SettingsWindow
        loading: true
        Settings {
            id: settingsWindow
            WlrLayershell.namespace: "blurPanel"
        }

    }

    LazyLoader {
        id: loader_PowerMenu
        loading: true

        PowerMenu {
            id: powerMenu
            WlrLayershell.namespace: "blurPanel"
        }
    }

    LazyLoader {
        id: loader_OSD
        loading: true

        OSD {
            id: osd
            WlrLayershell.namespace: "tethys.osd"
        }
    }



    // Global Functions
    function save_to_config() {
        let json = JSON.stringify(Theme.config, null, 2)
        configFile.setText(json)
        Theme.onConfigLoaded(json)
        // configFile.reload()
    }

    // Global Shell Shortcuts

    // Launcher Open
    GlobalShortcut {
        name: "OpenLauncher"
        appid: "TETHYS_SHELL"
        description: "Opens App Launcher"
        onPressed: loader_AppLauncher.item.toggle()
    }

    GlobalShortcut {
        name: "OpenSettings"
        appid: "TETHYS_SHELL"
        description: "Opens Settings App"
        onPressed: loader_SettingsWindow.item.toggle()
    }

    GlobalShortcut {
        name: "OpenPower"
        appid: "TETHYS_SHELL"
        description: "Opens PowerMenu"
        onPressed: loader_PowerMenu.item.toggle()
    }

    GlobalShortcut {
        name: "OpenTEST"
        appid: "TETHYS_SHELL"
        description: "Opens TEST"
        onPressed: loader_OSD.item.toggle()
    }

    // Brightness Control
    Connections { target: BrightnessService }

    Connections { target: AudioService }

    GlobalShortcut {
        name: "BrightnessUp"
        appid: "TETHYS_SHELL"
        description: "Increase brightness"
        onPressed: function() {
            console.log("BRIGHT: UP")
            BrightnessService.increaseBrightness()
        }
    }

    GlobalShortcut {
        name: "BrightnessDown"
        appid: "TETHYS_SHELL"
        description: "Decrease brightness"
        onPressed: function() {
            console.log("BRIGHT: DOWN")
            BrightnessService.decreaseBrightness()
        }
    }

    GlobalShortcut {
        name: "VolumeUp"
        appid: "TETHYS_SHELL"
        description: "Increase volume"
        onPressed: function() {
            AudioService.audio_increase()
        }
    }

    GlobalShortcut {
        name: "VolumeDown"
        appid: "TETHYS_SHELL"
        description: "Decrease volume"
        onPressed: function() {
            AudioService.audio_decrease()
        }
    }
}

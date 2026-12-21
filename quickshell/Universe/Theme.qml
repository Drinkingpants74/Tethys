pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
// import "ThemeLogic.js" as ThemeLogic

Singleton {
    id: root

    // Config file watcher — hot-reload layout on change
    // Config state — defaults loaded at startup
    property var configFile: null
    property var config: {
      "panel": {
        "position": "top",
        "extend": false,
        "float": true,
        "height": 24,
        "width": 550,
        "layout": {
          "left": [
            {
              "id": "tethys.workspaces"
            },
            {
              "id": "tethys.systemTray"
            }
          ],
          "center": [
            {
              "id": "tethys.clock"
            }
          ],
          "right": [
            {
              "id": "tethys.audio"
            },
            {
              "id": "tethys.networkmanager"
            },
            {
              "id": "tethys.battery"
            }
          ]
        }
      },
      "settings": {
        "theme": "unity",
        "blur": true,
        "transparency": 8,
        "borderWidth": 2,
        "cornerRadius": 16,
        "timeFormat": "h:mm AP",
        "iconStyle": "Rounded"
      }
    }
    property bool configReady: false
    property bool configChange: false

    signal configLoaded()
    signal themeUpdated()
    signal configUpdated()

    property var theme: {}

    // FileView {
    //     id: themeFile
    //     path: Quickshell.shellDir + "/themes/" + (root.config.settings?.theme || "unity") + ".json"
    //     blockLoading: true
    //     watchChanges: true
    //     onLoaded: root.onThemeLoaded(themeFile.text())
    //     onLoadFailed: root.onThemeFailed()
    //     onFileChanged: reload()
    // }

    // Color Holder
    property Item colors: Item {
        property color base: "#000000"
        property color surface: "#000000"
        property color text: "#000000"
        property color accent: "#000000"
        property color black: "#000000"
        property color red: "#000000"
        property color green: "#000000"
        property color yellow: "#000000"
        property color blue: "#000000"
        property color magenta: "#000000"
        property color cyan: "#000000"
        property color white: "#000000"
    }

    // Get Color with Transparency
    function get_color(colorName) {
        return ThemeLogic.add_alpha(colorName, ThemeLogic.int_to_hex(config.settings.transparency))
    }

    // Fonts
    readonly property string textFont: "Sans"
    property FontLoader iconFont: FontLoader {
        id: iconsFont
        // source: "../PiOS_Glyphs.ttf"
    }

    // Panel icon size
    property int icon_size: 18

    // Available Themes — auto-populated from `quickshell/themes/*.json`
    FolderListModel {
        id: themeFolder
        folder: "file://" + Quickshell.shellDir + "/themes"
        nameFilters: ["*.json"]
        showDotAndDotDot: false
        showDirs: false
    }

    function _populateThemes() {
        var themes = []
        for (var i = 0; i < themeFolder.count; i++) {
            var name = themeFolder.get(i, "fileName")
            // Strip the .json extension to get the theme name
            themes.push(name.slice(0, -5))
        }
        return themes
    }

    readonly property var availableThemes: _populateThemes()


    function initConfig(text) {
        root.config = ThemeLogic.parseConfig_JSON(text)
    }

    function onConfigLoaded(text) {
        root.config = ThemeLogic.parseConfig_JSON(text)
        root.configReady = true
        root.toggle_blur(false)
        root.set_icon_font(config.settings.iconStyle)
        root.configLoaded()
    }

    function onConfigFailed() {
        root.config = {}
        console.warn("Theme: config.json load failed")
        themeFile.reload()
    }

    function onConfigChanged(text) {
        root.config = ThemeLogic.parseConfig_JSON(text)
        root.configReady = true
        themeFile.reload()
        root.configLoaded()
    }

    function onThemeLoaded(text) {
        root.theme = ThemeLogic.parseTheme_JSON(text)

        root.colors.base = root.theme.base
        root.colors.surface = root.theme.surface
        root.colors.text = root.theme.text
        root.colors.accent = root.theme.accent
        root.colors.black = root.theme.black
        root.colors.red = root.theme.red
        root.colors.green = root.theme.green
        root.colors.yellow = root.theme.yellow
        root.colors.blue = root.theme.blue
        root.colors.magenta = root.theme.magenta
        root.colors.cyan = root.theme.cyan
        root.colors.white = root.theme.white
    }

    function onThemeFailed() {
        root.theme = {}
        console.warn("Theme: theme file load failed")
    }

    function onThemeChanged() {
        // Theme reloading is handled by the FileView in shell.qml
        // via onFileChanged/onLoaded hooks. This is kept as a
        // no-op hook in case external code wants to trigger a
        // themeUpdated signal.
        root.themeUpdated()
    }


    // Helper Functions
    function update_transparency(value) {
        root.config.settings.transparency = value
    }

    function toggle_blur(doToggle) {
        console.log("Updating Blur...")
        if (doToggle) {
            console.log("Toggle True")
            root.config.settings.blur = !root.config.settings.blur
        }
        Quickshell.execDetached(["hyprctl", "eval", `SetBlur(${root.config.settings.blur})`])
    }

    function set_icon_font(value) {
        config.settings.iconStyle = String(value)
        iconFont.source = Quickshell.shellDir + "/Fonts/MaterialSymbols_" + String(value) + ".ttf"
    }

    function set_theme(value) {
        root.config.settings.theme = value
    }

    function set_clock(value) {
        root.config.settings.timeFormat = value
    }

}

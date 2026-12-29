import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

import Quickshell.Services.Greetd


ShellRoot {
    id: shell


    Process {
        id: userProc
        command: ["getent", "passwd"]
        running: true
        stdout: StdioCollector {
            id: userCollector
            waitForEnd: true
            onStreamFinished: {
                const raw = userCollector.text.trim()
                if (!raw) return
                const lines = raw.split("\n")
                const users = []
                for (const line of lines) {
                    const parts = line.split(":")
                    const uid = parseInt(parts[2])
                    const userShell = parts[6] ?? ""
                    if (uid >= 1000 && uid < 65534 && !userShell.endsWith("/nologin") && !userShell.endsWith("/false")) {
                        users.push(parts[0])
                    }
                }
                shell.users = users
                shell.usersReady = true
                shell.user = users.length > 0 ? users[0] : ""
                console.log("users:", shell.users)
            }
        }
    }

    property string user: Quickshell.env("USER") ?? ""

    property var config: ({})
    property var users: []
    property bool configReady: false
    property bool systemReady: false
    property bool usersReady: false

    property string pendingPassword: ""
    property string authState: "idle" // "idle", "prompt", "checking", "failed", "launching"
    property var theme: ({})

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

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) return
            // greetd asks for the password once. If we have one queued, send it.
            if (shell.pendingPassword !== "") {
                Greetd.respond(shell.pendingPassword)
                shell.pendingPassword = ""
            } else {
                shell.authState = "prompt"
            }
        }

        function onReadyToLaunch() {
            shell.authState = "launching"
            // Launch the user's session — this runs via uwsm as configured
            // in /etc/greetd/config.toml [initial_session].
            Greetd.launch(["/usr/share/Tethys/extras/start-tethys"], [], true)
        }

        function onAuthFailure(message) {
            console.warn("Authentication failed:", message)
            shell.authState = "failed"
            passField.text = ""
            passField.focus = true
        }

        function onError(error) {
            console.warn("greetd error:", error)
            shell.authState = "failed"
        }
    }

    FileView {
        id: configFile
        path: "/usr/share/Tethys/extras/config.json" // Make `user` config folder inside `Tethys` to store current `config` and theme settings
        blockLoading: true
        blockWrites: true
        onLoaded: shell.config = shell.parseConfig_JSON(configFile.text())
        onLoadFailed: {
            console.log("FALLBACK")
            shell.config = shell.parseConfig_JSON(`{
                "panel": {
                    "position": "top",
                    "extend": false,
                    "float": true,
                    "height": 28,
                    "width": 550,
                    "layout": {
                        "left": [
                            { "id": "tethys.workspaces" },
                            { "id": "tethys.systemTray" }
                        ],
                        "center": [ { "id": "tethys.clock" } ],
                        "right": [
                            { "id": "tethys.audio" },
                            { "id": "tethys.networkmanager" },
                            { "id": "tethys.battery" }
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
                    "iconStyle": "Rounded",
                    "lockTime": 5,
                    "idleTime": 300
                },
                "wallpaper": "/usr/share/Tethys/extras/BKG.png",
                "screensaver": "/usr/share/Tethys/extras/SS.png"
            }`)
        }
    }

    onConfigChanged: {
        if (shell.config !== {} && shell.config?.settings?.theme) {
            themeFile.path = "/usr/share/Tethys/theme/Available/" + shell.config.settings.theme + ".json"
            shell.configReady = true
        }
    }

    Loader {
        id: loader_theme
        active: shell.configReady

        FileView {
            id: themeFile
            path: "/usr/share/Tethys/theme/Available/unity.json"
            blockLoading: true
            onLoaded: shell.onThemeLoaded(themeFile.text())
            onLoadFailed: {
                console.log("LOAD FAIL")
                shell.onThemeLoaded(`{
                  "name": "Unity",
                  "colors": {
                    "base": "#e95420",
                    "surface": "#300a24",
                    "text": "#e0e0e0",
                    "accent": "#77216f"
                  },
                  "palette": {
                    "black": "#2e3436",
                    "red": "#c01c28",
                    "green": "#26a269",
                    "yellow": "#f6e72b",
                    "blue": "#009de0",
                    "magenta": "#77216f",
                    "cyan": "#5e5c64",
                    "white": "#eeeeec"
                  }
                }`)
            }
        }
    }

    Loader {
        id: loader_login
        active: shell.systemReady && shell.usersReady
        anchors.fill: parent

        sourceComponent: PanelWindow {
            property var display: Hyprland.monitorFor(screen)

            implicitWidth: display.width
            implicitHeight: display.height

            color: "transparent"
            focusable: true

            Image {
                id: backgroundImage
                anchors.fill: parent
                asynchronous: true
                source: shell.get_screensaver()
                fillMode: Image.FillMode.Stretch
                visible: true
            }

            // Clock overlay
            SystemClock {
                id: clock
                precision: SystemClock.Seconds
            }

            Text {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.topMargin: Math.round(shell.height * 0.05)
                text: Qt.formatDateTime(clock.date, shell.config.settings.timeFormat)
                color: shell.colors.base
                font.family: "Sans"
                font.weight: 600
                font.pixelSize: parseInt(Math.round(shell.height * 0.10))
                wrapMode: Text.WrapAnywhere
            }


            // User picker
            ComboBox {
                id: userPicker
                enabled: shell.authState === "idle"
                width: parent.width * 0.25
                height: 64

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: bkg.top
                anchors.bottomMargin: 16

                model: shell.users
                currentIndex: 0
                editable: true
//                placeholderText: "Select user..."
                validator: RegularExpressionValidator { regularExpression: /^[a-zA-Z_][a-zA-Z0-9_-]*$/ }
//                style: ComboBoxStyle {
//                    background: Rectangle {
//                        color: "transparent"
//                    }
//                }
                contentItem: Text {
                    text: userPicker.editText
                    color: shell.colors.text
                    font.pixelSize: 14
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    anchors.fill: parent
                    anchors.margins: 12
                    elide: Text.ElideMiddle
                }
                background: Rectangle {
                    color: shell.colors.base.darker(2)
                    border.width: 3
                    border.color: shell.authState === "failed" ? shell.colors.red : shell.colors.accent
                    radius: shell.config?.settings?.cornerRadius ?? 8
                }
                delegate: ItemDelegate {
                    required property int index
                    required property var model
                    text: model[index] ?? ""
                    width: parent.width
                    contentItem: Text {
                        text: model[index] ?? ""
                        color: shell.colors.text
                        font.pixelSize: 14
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: (index === userPicker.currentIndex) ? shell.colors.accent : "transparent"
                        radius: 4
                    }
                }
                popup: T.Popup {
                    y: userPicker.height
                    width: userPicker.width
                    height: Math.min(contentItem.implicitHeight, userPicker.Window.height - topMargin - bottomMargin)
                    topMargin: 4
                    bottomMargin: 4
                    palette: userPicker.palette
                    background: Rectangle {
                        color: shell.colors.base.darker(2)
                        border.width: 3
                        border.color: shell.colors.accent
                        radius: shell.config?.settings?.cornerRadius ?? 8
                    }
                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: userPicker.delegateModel
                        currentIndex: userPicker.highlightedIndex
                        highlightMoveDuration: 0
                    }
                }
                onActivated: {
                    shell.user = model[index]
                    passField.focus = true
                }
            }

            // Password Prompt
            Rectangle {
                id: bkg

                visible: shell.authState !== "launching"
                color: shell.colors.base
                anchors.centerIn: parent
                width: parent.width * 0.25
                height: 64
                radius: shell.config.settings.cornerRadius
                border.width: 3
                border.color: shell.authState === "failed" ? shell.colors.red : shell.colors.accent

                TextField {
                    id: passField

                    focus: true
                    enabled: shell.authState === "idle"
                    visible: true
                    anchors.fill: bkg
                    anchors.margins: 12

                    placeholderText: shell.authState === "failed" ? "Wrong password" : "Enter Password..."
                    passwordCharacter: "*"
                    echoMode: TextField.Password
                    font.pixelSize: 14
                    background: Rectangle {
                        color: shell.colors.base.darker(2)
                        border.width: 1
                        border.color: shell.colors.surface
                        radius: 6
                    }
                    onAccepted: {
                        if (shell.authState !== "idle") return
                        shell.authState = "checking"
                        shell.pendingPassword = text
                        text = ""
                        // Start the greetd session for this user
                        Greetd.createSession(shell.user)
                    }
                }
            }
        }


    }

    function get_screensaver() {
        return shell.config?.screensaver ?? "/usr/share/Tethys/extras/BKG.png"
    }

    function onThemeLoaded(text) {
        console.log("LOADING THEME")
        shell.theme = shell.parseTheme_JSON(text)

        shell.colors.base = shell.theme.base
        shell.colors.surface = shell.theme.surface
        shell.colors.text = shell.theme.text
        shell.colors.accent = shell.theme.accent
        shell.colors.black = shell.theme.black
        shell.colors.red = shell.theme.red
        shell.colors.green = shell.theme.green
        shell.colors.yellow = shell.theme.yellow
        shell.colors.blue = shell.theme.blue
        shell.colors.magenta = shell.theme.magenta
        shell.colors.cyan = shell.theme.cyan
        shell.colors.white = shell.theme.white

        shell.systemReady = true
    }

    function parseTheme_JSON(text) {
        let defaults = { "base": "#ff1c1c", "surface": "#ff1c1c1c", "text": "ff#cdcdcd", "accent": "#ff6622ba" }
        var data = {}
        try { data = JSON.parse(text) || {}; } catch (e) { data = {}; }
        var src = data.colors || {};
        var pal = data.palette || {};
        var out = {};
        for (var key in defaults) { out[key] = get_valid_color(src[key], key); }
        // Palette colors: flatten into top-level (Qt handles alpha separately)
        for (var pk in pal) { out[pk] = get_valid_color(pal[pk], pk); }
        return out;
    }

    function get_valid_color(hex, key) {
        let defaults = { "base": "#ff1c1c", "surface": "#ff1c1c1c", "text": "ff#cdcdcd", "accent": "#ff6622ba" }
        var m = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(String(hex || ""));
        if (!m) { return hex; }
        var h = m[1];
        if (h.length === 3) { return ("#" + h[0] + h[0] + h[1] + h[1] + h[2] + h[2]); }
        if ((h.length === 6) || (h.length === 8)) { return ("#" + h); }
        return defaults[key]
    }

    function parseConfig_JSON(text) {
        try {
            return JSON.parse(text)
        } catch (e) {
            console.log("ThemeLogic: config parse error:", e.message)
            return {}
        }
    }
}

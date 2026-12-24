import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

import Quickshell.Services.Greetd


ShellRoot {
    id: shell

    readonly property string user: Quickshell.env("USER") ?? ""

    property var config: ({})
    property bool configReady: false

    property string pendingPassword: ""
    property string authState: "idle" // "idle", "prompt", "checking", "failed", "launching"
    property var theme: ({})

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) return
            // greetd asks for the password once. If we have one queued, send it.
            if (root.pendingPassword !== "") {
                Greetd.respond(root.pendingPassword)
                root.pendingPassword = ""
            } else {
                root.authState = "prompt"
            }
        }

        function onReadyToLaunch() {
            root.authState = "launching"
            // Launch the user's session — this runs via uwsm as configured
            // in /etc/greetd/config.toml [initial_session].
            Greetd.launch(["/usr/share/Tethys/extras/start-tethys"], [], true)
        }

        function onAuthFailure(message) {
            console.warn("Authentication failed:", message)
            root.authState = "failed"
            passField.text = ""
            passField.focus = true
        }

        function onError(error) {
            console.warn("greetd error:", error)
            root.authState = "failed"
        }
    }

    FileView {
        id: configFile
        path: "" // Make `user` config folder inside `Tethys` to store current `config` and theme settings
        blockLoading: true
        watchChanges: true
        blockWrites: true
        onLoaded: {

        } // Enable Greeter
        onLoadFailed: {
            shell.config = {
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
                "wallpaper": "~/.config/tethys/BKG.png",
                "screensaver": "~/.config/tethys/SS.png"
            }
        } // Use Base Theme
    }

    onConfigChanged: {
        if (config !== {}) {
            configReady = true
        }
    }

    Loader {
        id: loader_panel
        active: shell.configReady
        anchors.fill: parent
        sourceComponent: PanelWindow {
            property var display: Hyprland.monitorFor(screen)

            implicitWidth: display.width
            implicitHeight: display.height
            color: "transparent"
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
}

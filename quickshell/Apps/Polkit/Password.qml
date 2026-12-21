import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Universe
import qs.Widgets as Widgets
import QtQuick
import QtQuick.Controls
import qs.Apps.Notifications



PanelWindow {
    id: root

    property var display: Hyprland.monitorFor(screen)

    implicitWidth: display.width * 0.25
    implicitHeight: 128

    color: "transparent"
    focusable: true
    // WlrLayershell.layer: WlrLayer.Overlay
    // WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property string service: "none" // "none" - No Request | "PAM" - PAM Service Request | "POL" - Polkit Request | "LOCK" - IdleScreen lock/unlock (uses PAMService)

    Connections {
        id: pamConn
        target: PAMService

        function onGetResponseRequired(responseRequired) {
            if (responseRequired) {
                passField.enabled = true
            }
        }

        function onFailed(reason) {
            passField.enabled = true
            NotificationManager.addNotification({
                id: Date.now(),
                summary: "PAM: Failed",
                body: reason,
                appName: "Tethys Shell",
                closed: false,
                dismiss: function() { this.closed = true },
                expire: function() { this.closed = true }
            })

        }

        function onGetMessage(message) {
            // root.prompt.text = String(message)
            // root.passField.placeholderText = String(message)
        }
    }
    Connections {
        id: polConn
        target: PolkitService

        function onGetResponseRequired(responseRequired) {
            if (responseRequired) {
                passField.enabled = true
            }
        }

        function onFailed(reason) {
            passField.enabled = true
            NotificationManager.addNotification({
                id: Date.now(),
                summary: "Polkit: Failed",
                body: reason,
                appName: "Tethys Shell",
                closed: false,
                dismiss: function() { this.closed = true },
                expire: function() { this.closed = true }
            })

        }

        function onGetMessage(message) {
            root.prompt.text = message ? message : ""
            root.passField.placeholderText = message ? message : ""
        }
    }
//     Connections {
//         target: IdleScreen
//
//         function onGetPassword(prompt) {
//             root.prompt.text = prompt ? prompt : "Enter Password"
//             root.passField.placeholderText = prompt ? prompt : "Enter Password"
//             root.passField.enabled = true
//             root.passField.focus = true
//         }
//
//         function onAuthSucceeded() {
//             root.hide()
//             root.set_service("none")
//         }
//
//         function onAuthFailed() {
//             root.passField.enabled = true
//             root.passField.selectAll()
//             root.prompt.text = "Authentication failed. Try again."
//             NotificationManager.addNotification({
//                 id: Date.now(),
//                 summary: "Idle Screen: Locked",
//                 body: "Authentication failed",
//                 appName: "Tethys Shell",
//                 closed: false,
//                 dismiss: function() { this.closed = true },
//                 expire: function() { this.closed = true }
//             })
//         }
//
//         function onPamError(message) {
//             root.passField.enabled = true
//             root.prompt.text = message
//         }
//     }

    Rectangle {
        id: bkg

        color: Theme.get_color(Theme.colors.base)
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.left: parent.left
        height: parent.height// - 16
        radius: Theme.config.settings.cornerRadius
        border.width: 3
        border.color: Theme.get_color(Theme.colors.accent)
    }

    TextField {
        id: passField

        focus: true
        enabled: true
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.left: parent.left
        anchors.margins: 12
        height: parent.height - (16 + (anchors.margins * 2))

        placeholderText: "Enter Password..."
        passwordCharacter: "*"
        echoMode: TextField.Password
        font.pixelSize: 14
        background: Rectangle {
            color: Theme.colors.base.darker(2)
            border.width: 1
            border.color: Theme.colors.surface
            radius: 6
        }
        onAccepted: {
            enabled = false
            root.sendPassword(text)
        }
    }

    Text {
        id: prompt

        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        font.family: Theme.textFont
        font.pixelSize: 12
        anchors.bottomMargin: 6

        text: "Enter Password"
    }


    // Helper Functions

    function sendPassword(password) {
        if ((root.service === "PAM") || (root.service === "LOCK")) {
            PAMService.getPassword(password)
        } else if (root.service === "POL") {
            PolkitService.getPassword(password)
        }
    }

    function set_service(name) {
        root.service = name
        if (name === "none") {
            passField.enabled = false
        } else {
            passField.enabled = true
        }
    }

    function show() {
        root.visible = true
    }

    function hide() {
        root.visible = false
    }

}

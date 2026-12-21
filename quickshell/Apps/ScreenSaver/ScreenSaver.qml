import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import qs.Universe
import qs.Apps.Polkit

WlSessionLock {
    id: root

    Connections { target: PAMService }

    property bool sessionLocked: false

    // implicitWidth: display.width * 0.25
    // implicitHeight: 128

    // WlrLayershell.layer: WlrLayer.Overlay
    // WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    WlSessionLockSurface {
        id: lockSurface

        color: "transparent"

        Image {
            id: backgroundImage
            anchors.fill: parent
            asynchronous: true
            source: root.get_screensaver()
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
            anchors.topMargin: Math.round(lockSurface.height * 0.05)
            text: Qt.formatDateTime(clock.date, Theme.config.settings.timeFormat)
            color: Theme.colors.base
            font.family: Theme.textFont
            font.weight: 600
            font.pixelSize: parseInt(Math.round(lockSurface.height * 0.10))
            wrapMode: Text.WrapAnywhere
        }

        // Password {}

        // Password Prompt

        Rectangle {
            id: bkg

            visible: sessionLocked
            color: Theme.get_color(Theme.colors.base)
            anchors.centerIn: parent
            width: parent.width * 0.25
            height: 64
            radius: Theme.config.settings.cornerRadius
            border.width: 3
            border.color: Theme.get_color(Theme.colors.accent)

            TextField {
                id: passField

                focus: true
                enabled: sessionLocked
                visible: sessionLocked
                anchors.fill: parent
                anchors.margins: 12
                height: parent.height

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
        }

    }


    function set_locked() {
        root.locked = true
    }

    function set_unlocked() {
        root.locked = false
    }

    function get_screensaver() {
        return Theme.config.screensaver ?? "../../../extras/BKG.png"
    }

    function sendPassword(text){
        PAMService.getPassword(text)
        // parent.passPassword(text)
    }

}

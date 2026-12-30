import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import qs.Universe
import qs.Widgets as Widgets

PanelWindow {
    id: root
    visible: false
    focusable: true
    color: "transparent" // Rectangle is Base

    implicitWidth: 300
    implicitHeight: 520

    Rectangle {
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius
        color: Theme.get_color(Theme.colors.surface)

        Text {
            id: label
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.left: parent.left
            anchors.margins: 16
            text: "Power Menu"
            font.pixelSize: 18
            font.weight: 600
            horizontalAlignment: Text.AlignHCenter
            color: Theme.colors.text
        }

        Widgets.Button {
            id: logoutButton
            anchors.top: label.bottom
            anchors.right: parent.right
            anchors.left: parent.left
            anchors.margins: 16
            height: 100
            text: "Logout"
            onClicked: Hyprland.dispatch('hl.dsp.exec_raw "logout"')
        }

        Widgets.Button {
            id: suspendButton
            anchors.top: logoutButton.bottom
            anchors.right: parent.right
            anchors.left: parent.left
            anchors.margins: 16
            height: 100
            text: "Suspend"
            onClicked: Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:LidClose"')
            // Hyprland.dispatch('hl.dsp.exec_raw "systemctl suspend"')
        }

        Widgets.Button {
            id: rebootButton
            anchors.top: suspendButton.bottom
            anchors.right: parent.right
            anchors.left: parent.left
            anchors.margins: 16
            text: "Reboot"
            height: 100
            onClicked: Hyprland.dispatch('hl.dsp.exec_raw "systemctl reboot"')
        }

        Widgets.Button {
            id: powerButton
            anchors.top: rebootButton.bottom
            anchors.right: parent.right
            anchors.left: parent.left
            anchors.margins: 16
            text: "Shutdown"
            height: 100
            onClicked: Hyprland.dispatch('hl.dsp.exec_raw "systemctl poweroff"')
        }

        Widgets.Button {
            id: cancelButton
            anchors.top: powerButton.bottom
            anchors.right: parent.right
            anchors.left: parent.left
            anchors.margins: 16
            text: "Cancel"
            height: 100
            onClicked: root.hide()
        }
    }



    // === Show / Hide ===

    function show() {
        visible = true
    }

    function hide() {
        // visible = false
        Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenPower"')
    }

    function toggle() {
        visible ? hide() : show()
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.hide()
    }

}

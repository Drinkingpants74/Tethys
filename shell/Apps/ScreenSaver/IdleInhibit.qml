import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Universe

Text {
    id: root

    property bool doInhibit: false

    text: "\ue046"
    font.family: Theme.iconFont.name
    font.weight: 600
    font.pixelSize: Math.round(Theme.config.panel.height * 0.65)
    color: root.doInhibit ? Theme.colors.red : Theme.colors.text

    MouseArea {
        id: mouse
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: root.doInhibit = !root.doInhibit
    }

    IdleInhibitor {
        window: root
        enabled: root.doInhibit
    }
}

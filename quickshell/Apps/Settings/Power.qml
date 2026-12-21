import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io as Io
import qs.Universe
import qs.Widgets as Widgets

// Power Settings Panel

Rectangle {
    id: root
    anchors.fill: parent
    color: "transparent"
    radius: Theme.config.settings.cornerRadius

    Text {
        anchors.centerIn: parent
        text: "Power Settings"
        color: Theme.colors.text
    }
}

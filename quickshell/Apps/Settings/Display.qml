import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io as Io
import qs.Universe
import qs.Widgets as Widgets

// Display Settings Panel

Rectangle {
    id: root
    anchors.fill: parent
    color: "transparent"
    radius: Theme.config.settings.cornerRadius

    property var display: Hyprland.monitorFor(screen)

    Text {
        anchors.centerIn: parent
        text: "Display Settings"
        color: Theme.colors.text
    }
}

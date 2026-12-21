import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io as Io
import qs.Universe
import qs.Widgets as Widgets
import qs.Apps.Network

// Network & Bluetooth Settings Panel

Rectangle {
    id: root
    anchors.fill: parent
    color: "transparent"
    radius: Theme.config.settings.cornerRadius

    // Parent Row | Splits Bluetooth and Internet
    Column {
        id: networkColumn
        width: root.width / 2
        anchors.left: parent.left
        anchors.right: bluetoothColumn.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 16
        Text {
            text: "Bluetooth Settings"
            color: Theme.colors.text
        }

        // Network Toggle
        // Show Multiple Connections (if multiple connections active)
        // Show Network Scan

    }

    Column {
        id: bluetoothColumn
        width: root.width / 2
        anchors.right: parent.right
        anchors.left: networkColumn.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 16
        Text {
            text: "Bluetooth Settings"
            color: Theme.colors.text
        }

        // Bluetooth Toggle
        // Show Connected Device
        // Show Scan Button - Scan for 10 second intervals only
        // Show Device Scan
    }
}

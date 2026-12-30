import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import qs.Universe
import qs.Widgets as Widgets

// Standalone Fingerprint Window (for use in shell.qml loader)
// Note: This is kept for backward compatibility. The primary entry point
// is now the Fingerprint page inside Settings (page index 5).
PanelWindow {
    id: root
    visible: false
    focusable: true
    color: "transparent"

    property var display: Hyprland.monitorFor(screen)

    implicitWidth: 360
    implicitHeight: 460

    // Reuse the FingerprintPage component inside a PanelWindow
    Rectangle {
        anchors.fill: parent
        anchors.margins: 0
        radius: Theme.config.settings.cornerRadius
        border.width: 3
        border.color: Theme.get_color(Theme.colors.accent)
        color: Theme.get_color(Theme.colors.accent.darker(3))

        FingerprintPage {
            anchors.fill: parent
            anchors.margins: 0
        }
    }

    function show() {
        root.visible = true
    }

    function hide() {
        root.visible = false
    }

    function toggle() {
        if (root.visible)
            root.hide()
        else
            root.show()
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.hide()
    }
}

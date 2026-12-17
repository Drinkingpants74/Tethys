import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Universe

Text {
    id: workspacesIcon

    readonly property var monitor: {
        var window = QsWindow.window
        var screen = window ? window.screen : null
        return screen ? Hyprland.monitorFor(screen) : Hyprland.focusedMonitor
    }

    text: String(activeWorkspaceId())
    font.family: Theme.textFont
    font.weight: 600
    font.pixelSize: Math.round(Theme.config.panel.height * 0.65)
    color: Theme.colors.text

    MouseArea {
        anchors.fill: parent
        onClicked: parent.parent.popupRequested(workspacesIcon)
        cursorShape: Qt.PointingHandCursor
    }

    function activeWorkspaceId() {
        return monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : -1
    }
}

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

    property var display: Hyprland.monitorFor(screen)

    implicitWidth: display.width * 0.5
    implicitHeight: display.height * 0.5

    // Get List of Binds:
    // hyprctl binds -j

    Process {
        id: getProc
        running: false
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                console.warn("[Keybinds]: Failed to read Keybinds")
            }
        }
    }

    property var appList: DesktopEntries.applications

    Rectangle {
        id: bkg

        color: Theme.get_color(Theme.colors.surface)// ThemeLogic.add_alpha(Theme.colors.surface, Theme.transparency)
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius
        border.width: 3
        border.color: Theme.get_color(Theme.colors.surface.darker(2))
    }
}

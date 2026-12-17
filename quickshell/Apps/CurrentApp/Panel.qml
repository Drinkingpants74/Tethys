import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import qs.Universe

Text {
    id: batteryPercent

    readonly property bool isVertical: (Theme.config.panel.position === "left") || (Theme.config.panel.position === "right")

    visible: true
    font.weight: 600
    font.pixelSize: Math.round(Theme.config.panel.height * 0.55)
    font.family: Theme.textFont

    text: get_currentApp()
    color: Theme.colors.text


    function get_currentApp() {
        if (Hyprland.activeToplevel) { return String(Hyprland.activeToplevel.title) }
        return "Desktop"
    }

}

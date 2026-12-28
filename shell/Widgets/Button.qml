import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Shapes
import qs.Universe
import Quickshell.Hyprland
import Quickshell.Wayland

Rectangle {
    id: root

    // === Customizable Properties ===

    /** Button text label */
    property alias text: label.text

    /** Click handler. Called when the button is pressed. */
    signal clicked()
    signal right_clicked()

    /** Hover highlight color */
    property color hoverColor: Theme.get_color(Theme.colors.blue.lighter(1.15))

    /** Pressed color */
    property color pressedColor: Theme.get_color(Theme.colors.accent.darker(1.15))


    // === Layout ===

    width: 100
    height: 36
    radius: Theme.config.settings.cornerRadius
    color: root.enabled ? (mouse.pressed ? pressedColor : mouse.containsMouse ? hoverColor : Theme.get_color(Theme.colors.base)) : Theme.get_color(Theme.colors.base.darker(2))
    border.width: 2
    border.color: root.enabled ? (mouse.pressed ? pressedColor : mouse.containsMouse ? hoverColor : Theme.get_color(Theme.colors.accent)) : Theme.get_color(Theme.colors.accent.darker(2))

    // === Interaction ===

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        onClicked: function(mouse) {
            if (mouse.button === Qt.RightButton) { root.right_clicked() }
            else { root.clicked() }
        }
        cursorShape: Qt.PointingHandCursor
    }


    // === Label ===

    Text {
        id: label
        anchors.centerIn: parent
        text: "Button"
        color: root.enabled ? Theme.colors.text : Theme.colors.text.lighter(2)
        font.pixelSize: 14
        font.bold: true
    }
}

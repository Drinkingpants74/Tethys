import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io as Io
import qs.Universe
import qs.Widgets as Widgets

// Theme Settings Panel

Rectangle {
    id: root
    anchors.fill: parent
    color: Theme.get_color(Theme.colors.surface.darker(3.0))
    radius: Theme.config.settings.cornerRadius

    // Two-column layout: labels left, controls right.
    // Dropdowns open downward in the right column with nothing below them.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        Row {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Theme:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }
            Widgets.Dropdown {
                currentItem: Theme.config.settings.theme
                items: Theme.availableThemes
                onItemSelected: function(index) {
                    Theme.set_theme(Theme.availableThemes[index])
                }
            }
        }

        Row {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Blur:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }
            Widgets.Button {
                text: Theme.config.settings.blur ? "True" : "False"
                onClicked: {
                    Theme.toggle_blur(true)
                }
            }
        }

        Row {
            Layout.fillWidth: true
            spacing: 16

            Text {
                id: transText
                text: "Transparency (" + root.get_transparency(Theme.config.settings.transparency) + ") :"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }
            Slider {
                Layout.fillWidth: true
                from: 0
                to: 15
                stepSize: 1
                value: Theme.config.settings.transparency
                onValueChanged: {
                    transText.text = "Transparency (" + root.get_transparency(value) + ") :"
                    Theme.update_transparency(value)
                }
            }
        }

        Row {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Clock Style:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }
            Widgets.Dropdown {
                currentItem: Theme.config.settings.timeFormat
                items: ["h:mm AP", "hh:mm AP", "hh:mm", "hh:mm:ss"]
                onItemSelected: function(index) {
                    Theme.set_clock(items[index])
                }
            }
        }
    }

    function get_transparency(value) {
        let transparency = 1 - (value / 15.0)
        transparency *= 100
        return String(Math.round(transparency)) + "%"
    }
}

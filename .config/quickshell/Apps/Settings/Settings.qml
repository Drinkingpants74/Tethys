import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io as Io
import qs.Universe
import qs.Widgets as Widgets

PanelWindow {
    id: root
    visible: false
    focusable: true
    color: "transparent" // Rectangle is Base

    property var display: Hyprland.monitorFor(screen)

    implicitWidth: display.width * 0.65
    implicitHeight: display.height * 0.65

    Rectangle {
        anchors.fill: parent
        color: Theme.get_color(Theme.colors.accent.darker(3))
        radius: Theme.config.settings.cornerRadius

        Rectangle {
            id: header
            implicitHeight: 48
            implicitWidth: 32
            anchors {
                top: parent.top
                right: parent.right
                left: parent.left
            }
            topLeftRadius: Theme.config.settings.cornerRadius
            topRightRadius: Theme.config.settings.cornerRadius
            color: Theme.get_color(Theme.colors.base.darker(1.5))
            Text {
                id: label
                anchors.fill: parent
                anchors.leftMargin: 64
                anchors.topMargin: 3
                text: "Settings"
                font.pixelSize: 32
                font.weight: 600
                horizontalAlignment: Text.Left
                verticalAlignment: Text.Center
                color: Theme.colors.text
            }
        }

        // Row {
        //     id: mainWindow
        //     anchors.top: header.bottom
        //     anchors.left: parent.left
        //     anchors.right: parent.right
        //     anchors.bottom: parent.bottom
        //     spacing: 16

//         Column {
//             id: sideBar
//             spacing: 16
//             anchors.top: header.bottom
//             anchors.left: parent.left
//             // anchors.right: parent.right
//             anchors.bottom: parent.bottom
//
//             // implicitHeight:
//             width: 175

        Widgets.Button {
            id: networkButton
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.margins: 16
            text: "Network"
            width: 150
            height: 75
        }

        Widgets.Button {
            id: displayButton
            anchors.top: networkButton.bottom
            anchors.left: parent.left
            anchors.margins: 16
            text: "Display"
            width: 150
            height: 75
        }

        Widgets.Button {
            id: themeButton
            anchors.top: displayButton.bottom
            anchors.left: parent.left
            anchors.margins: 16
            text: "Theme"
            width: 150
            height: 75
        }

        Widgets.Button {
            id: powerButton
            anchors.top: themeButton.bottom
            anchors.left: parent.left
            anchors.margins: 16
            text: "Power"
            width: 150
            height: 75
        }

        Widgets.Button {
            id: aboutButton
            anchors.top: powerButton.bottom
            anchors.left: parent.left
            anchors.margins: 16
            text: "About"
            width: 150
            height: 75
            onClicked: {
                root.visible = false
                Hyprland.dispatch('hl.dsp.exec_raw "foot --title=TETHYS_AboutWindow --hold -e fastfetch"')
            }
        }

        Widgets.Button {
            id: saveButton
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: 16
            text: "Apply"
            width: 64
            height: 32
            onClicked: {
                // Write Settings to Config File
                shell.save_to_config()
            }
        }

        Widgets.Button {
            id: cancelButton
            anchors.bottom: parent.bottom
            anchors.left: saveButton.right
            anchors.margins: 16
            text: "Cancel"
            width: 64
            height: 32
            onClicked: {
                // Reset Settings from Config File
            }
        }

        // }

        Rectangle {
            id: networkPanel
            // anchors.fill: parent
            anchors.top: header.bottom
            anchors.left: networkButton.right
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 8
            color: Theme.get_color(Theme.colors.surface.darker(3.0))
            border.width: 5
            radius: Theme.config.settings.cornerRadius

            Row {
                id: themeDropdown
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                spacing: 12
                Text {
                    text: "Theme:"
                    color: Theme.colors.text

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
                id: blurToggle
                anchors.top: themeDropdown.bottom
                anchors.left: parent.left
                anchors.margins: 16
                spacing: 12
                Text {
                    text: "Blur:"
                    color: Theme.colors.text

                }

                Widgets.Button {
                    text: Theme.config.settings.blur ? "True" : "False"
                    onClicked: {
                        Theme.toggle_blur(true)
                    }
                }
            }

            Row {
                id: transparencySlider
                anchors.top: blurToggle.bottom
                anchors.left: parent.left
                anchors.margins: 16
                spacing: 12
                Text {
                    id: transText
                    text: "Transparency (" + root.get_transparency(Theme.config.settings.transparency) + ") :"
                    color: Theme.colors.text

                }

                Slider {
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
                id: timeDropdown
                anchors.top: transparencySlider.bottom
                anchors.left: parent.left
                anchors.margins: 16
                spacing: 12
                Text {
                    text: "Clock Style:"
                    color: Theme.colors.text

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

        // }

    }


    // Theme Settings
    // - Blur: On/Off
    // - Transparency: Scale - "f" <-> "0" | Convert Single Hex to Double Hex Value
    // - Base Theme: unity, midnight, black, etc.


    // Display Settings



    // === Show / Hide ===

    function show() {
        root.visible = true
    }

    function hide() {
        root.visible = false
    }

    function toggle() {
        root.visible ? root.hide() : root.show()
    }

    function get_transparency(value) {
        let transparency = 1 - (value / 15.0)
        transparency *= 100
        return String(Math.round(transparency)) + "%"
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.hide()
    }

    // GlobalShortcut {
    //     name: "ClosePopUp"
    //     appid: "PiOS_SHELL"
    //     description: "Closes PopUp Window/Widget"
    //     onPressed: root.hide()
    // }
}

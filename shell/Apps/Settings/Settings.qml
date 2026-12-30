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
    visible: true
    focusable: true
    color: "transparent" // Rectangle is Base

    property int activePage: 0 // 0=Theme, 1=Network, 2=Display, 3=Power, 4=About, 5=Fingerprint
    property var display: Hyprland.monitorFor(screen)

    implicitWidth: (display.width / display.scale) * 0.65
    implicitHeight: (display.height / display.scale) * 0.65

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


        // function showPage(index) {
        //     root.activePage = index
        // }

        // Sidebar buttons
        Widgets.Button {
            id: networkButton
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.margins: 12
            text: "Network"
            width: 150
            height: 50
            onClicked: root.activePage = 1
            enabled: root.activePage !== 1
        }

        Widgets.Button {
            id: displayButton
            anchors.top: networkButton.bottom
            anchors.left: parent.left
            anchors.margins: 12
            text: "Display"
            width: 150
            height: 50
            onClicked: root.activePage = 2
            enabled: root.activePage !== 2
        }

        Widgets.Button {
            id: themeButton
            anchors.top: displayButton.bottom
            anchors.left: parent.left
            anchors.margins: 12
            text: "Theme"
            width: 150
            height: 50
            onClicked: root.activePage = 0
            enabled: root.activePage !== 0
        }

        Widgets.Button {
            id: powerButton
            anchors.top: themeButton.bottom
            anchors.left: parent.left
            anchors.margins: 12
            text: "Power"
            width: 150
            height: 50
            onClicked: root.activePage = 3
            enabled: root.activePage !== 3
        }

        Widgets.Button {
            id: fingerprintButton
            anchors.top: powerButton.bottom
            anchors.left: parent.left
            anchors.margins: 12
            text: "Fingerprint"
            width: 150
            height: 50
            onClicked: root.activePage = 5
            enabled: root.activePage !== 5
        }

        Widgets.Button {
            id: aboutButton
            anchors.top: fingerprintButton.bottom
            anchors.left: parent.left
            anchors.margins: 12
            text: "About"
            width: 150
            height: 50
            onClicked: {
                root.visible = false
                Hyprland.dispatch('hl.dsp.exec_raw "foot --title=tethys_info_float --hold -e fastfetch --config /usr/share/Tethys/extras/fastfetch.json"')
            }
        }

        Widgets.Button {
            id: saveButton
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.topMargin: 24
            anchors.bottomMargin: 12
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            text: "Apply"
            width: 64
            height: 32
            onClicked: {
                // Apply Display settings if on that page
                if (root.activePage === 2 && displayLoader.item) {
                    displayLoader.item.applySettings()
                }
                // Write Settings to Config File
                shell.save_to_config()
            }
        }

        Widgets.Button {
            id: cancelButton
            anchors.bottom: parent.bottom
            anchors.left: saveButton.right
            anchors.topMargin: 24
            anchors.bottomMargin: 12
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            text: "Cancel"
            width: 64
            height: 32
            onClicked: {
                // Reset Display settings if on that page
                if (root.activePage === 2 && displayLoader.item) {
                    displayLoader.item.resetSettings()
                }
                // Reset Settings from Config File
                Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenSettings"')
            }
        }

        // Page content area
        // Each page is loaded into its own Loader; only the active one is in the tree.
        // Pages anchor to the content area (the parent Rectangle) so they share geometry.
        Rectangle {
            id: contentArea
            anchors.top: header.bottom
            anchors.left: networkButton.right
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 8
            color: Theme.get_color(Theme.colors.surface.darker(3.0))
            border.width: 5
            border.color: Theme.get_color(Theme.colors.accent.darker(3.0))
            radius: Theme.config.settings.cornerRadius

            Loader {
                id: themeLoader
                anchors.fill: parent
                active: root.activePage === 0
                source: "Themes.qml"
                visible: root.activePage === 0
            }

            Loader {
                id: networkLoader
                anchors.fill: parent
                active: root.activePage === 1
                source: "Network.qml"
                visible: root.activePage === 1
            }

            Loader {
                id: displayLoader
                anchors.fill: parent
                active: root.activePage === 2
                source: "Display.qml"
                visible: root.activePage === 2
            }

            Loader {
                id: powerLoader
                anchors.fill: parent
                active: root.activePage === 3
                source: "Power.qml"
                visible: root.activePage === 3
            }

            Loader {
                id: fingerprintLoader
                anchors.fill: parent
                active: root.activePage === 5
                source: "Fingerprint.qml"
                visible: root.activePage === 5
            }
        }

    }

    onActivePageChanged: {
        if (root.activePage === 2 && displayLoader.item) {
            displayLoader.item.resetSettings()
        }
    }


    Shortcut {
        sequence: "Escape"
        onActivated: Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenSettings"')
    }
}

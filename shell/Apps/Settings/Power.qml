pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.UPower as UPower
import Quickshell.Hyprland
import qs.Universe
import qs.Widgets as Widgets

// Power Settings Panel — inside Settings app

Rectangle {
    id: root
    anchors.fill: parent
    color: Theme.get_color(Theme.colors.surface.darker(3.0))
    radius: Theme.config.settings.cornerRadius

    // ── Layout ──
    Column {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // ─── Title ───
        Text {
            text: "Power"
            font.pixelSize: 22
            font.bold: true
            color: Theme.colors.text
        }

        Text {
            width: parent.width
            text: "Manage power profiles, screen lock, idle behavior, and battery icon style."
            font.pixelSize: 12
            color: Theme.colors.text + "88"
        }

        // ─── Power Profile Section ───
        Column {
            width: parent.width
            spacing: 12

            Text {
                text: "Power Profile"
                font.pixelSize: 14
                font.bold: true
                color: Theme.colors.text
            }

            Text {
                width: parent.width
                text: "Current: " + UPower.PowerProfiles.profile
                font.pixelSize: 13
                color: {
                    if (UPower.PowerProfiles.profile === "performance") return Theme.colors.blue
                    if (UPower.PowerProfiles.profile === "power-saver") return Theme.colors.green
                    return Theme.colors.text
                }
                font.bold: true
            }

            Row {
                width: parent.width
                spacing: 8

                Repeater {
                    model: ["power-saver", "balanced", "performance"]

                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: (parent.width - 16) / 3
                        height: 64
                        radius: Theme.config.settings.cornerRadius

                        property string profileName: {
                            if (modelData === "power-saver") return "Power Saver"
                            if (modelData === "balanced") return "Balanced"
                            return "Performance"
                        }
                        property color profileColor: {
                            if (modelData === "power-saver") return Theme.colors.green
                            if (modelData === "balanced") return Theme.colors.text
                            return Theme.colors.blue
                        }
                        property bool isActive: UPower.PowerProfiles.profile === modelData
                        property bool isDisabled: modelData === "performance" && !UPower.hasPerformanceProfile

                        color: isActive ? profileColor + "33" : Theme.get_color(Theme.colors.base)
                        border.width: 1
                        border.color: isActive ? profileColor : Theme.get_color(Theme.colors.accent)

                        Column {
                            anchors.centerIn: parent
                            spacing: 4

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: {
                                    if (modelData === "power-saver") return "\uec1a"
                                    if (modelData === "balanced") return "\uf418"
                                    return "\ue9e4"
                                }
                                font.family: Theme.iconFont.name
                                font.pixelSize: 24
                                color: profileColor
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: profileName
                                font.pixelSize: 12
                                font.bold: true
                                color: profileColor
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            enabled: !isDisabled
                            onClicked: {
                                Hyprland.dispatch('hl.dsp.exec_raw "powerprofilesctl set ' + modelData + '"')
                            }
                        }
                    }
                }
            }
        }

        // ─── Separator ───
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.colors.text + "22"
        }

        // ─── Lock Time Section ───
        Column {
            width: parent.width
            spacing: 10

            Row {
                spacing: 12

                Text {
                    text: "Lock Time"
                    font.pixelSize: 14
                    font.bold: true
                    color: Theme.colors.text
                }

                Text {
                    text: "(seconds before screen locks)"
                    font.pixelSize: 12
                    color: Theme.colors.text + "88"
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                Text {
                    text: lockTimeSlider.value.toFixed(0) + "s"
                    font.pixelSize: 14
                    font.bold: true
                    color: Theme.colors.text
                }

                Slider {
                    id: lockTimeSlider
                    width: 200
                    from: 0
                    to: 600
                    value: Theme.config.settings.lockTime
                    stepSize: 5
                    // activeFocusOnPress: true

                    handle: Rectangle {
                        x: lockTimeSlider.leftPadding + lockTimeSlider.handlePosition * (lockTimeSlider.availableWidth - width)
                        y: lockTimeSlider.topPadding + lockTimeSlider.height / 2 - height / 2
                        width: 16
                        height: 16
                        radius: 8
                        color: lockTimeSlider.activeFocus ? Theme.colors.green : Theme.colors.text
                    }
                }
            }

            Text {
                text: "Config value: " + Theme.config.settings.lockTime
                font.pixelSize: 11
                color: Theme.colors.text + "66"
            }
        }

        // ─── Separator ───
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.colors.text + "22"
        }

        // ─── Idle Time Section ───
        Column {
            width: parent.width
            spacing: 10

            Row {
                spacing: 12

                Text {
                    text: "Idle Time"
                    font.pixelSize: 14
                    font.bold: true
                    color: Theme.colors.text
                }

                Text {
                    text: "(seconds before screensaver/idle)"
                    font.pixelSize: 12
                    color: Theme.colors.text + "88"
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                Text {
                    text: idleTimeSlider.value.toFixed(0) + "s"
                    font.pixelSize: 14
                    font.bold: true
                    color: Theme.colors.text
                }

                Slider {
                    id: idleTimeSlider
                    width: 200
                    from: 0
                    to: 3600
                    value: Theme.config.settings.idleTime
                    stepSize: 30
                    // activeFocusOnPress: true

                    handle: Rectangle {
                        x: idleTimeSlider.leftPadding + idleTimeSlider.handlePosition * (idleTimeSlider.availableWidth - width)
                        y: idleTimeSlider.topPadding + idleTimeSlider.height / 2 - height / 2
                        width: 16
                        height: 16
                        radius: 8
                        color: idleTimeSlider.activeFocus ? Theme.colors.green : Theme.colors.text
                    }
                }
            }

            Text {
                text: "Config value: " + Theme.config.settings.idleTime
                font.pixelSize: 11
                color: Theme.colors.text + "66"
            }
        }

        // ─── Separator ───
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.colors.text + "22"
        }

        // ─── Battery Style Section ───
        Column {
            width: parent.width
            spacing: 12

            Text {
                text: "Battery Style"
                font.pixelSize: 14
                font.bold: true
                color: Theme.colors.text
            }

            Text {
                width: parent.width
                text: "Current: " + (Theme.config.settings.batteryStyle || "horizontal")
                font.pixelSize: 13
                color: Theme.colors.text
                font.bold: true
            }

            Row {
                width: parent.width
                spacing: 8

                Repeater {
                    model: ["horizontal", "vertical"]

                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: (parent.width - 8) / 2
                        height: 56
                        radius: Theme.config.settings.cornerRadius

                        property bool isActive: Theme.config.settings.batteryStyle === modelData

                        color: isActive ? Theme.colors.green + "33" : Theme.get_color(Theme.colors.base)
                        border.width: 1
                        border.color: isActive ? Theme.colors.green : Theme.get_color(Theme.colors.accent)

                        Row {
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                text: modelData === "horizontal" ? "\uf304" : "\uebdc"
                                font.family: Theme.iconFont.name
                                font.pixelSize: 20
                                color: isActive ? Theme.colors.green : Theme.colors.text
                            }

                            Text {
                                text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                                font.pixelSize: 13
                                font.bold: true
                                color: isActive ? Theme.colors.green : Theme.colors.text
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Theme.config.settings.batteryStyle = modelData
                            }
                        }
                    }
                }
            }
        }
    }
}

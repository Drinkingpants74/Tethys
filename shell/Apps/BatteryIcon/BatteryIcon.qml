import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower as UPower
import qs.Universe

Item {
    id: batteryPercent

    readonly property bool isVertical: (Theme.config.panel.position === "left") || (Theme.config.panel.position === "right")
    readonly property UPower.UPowerDevice battery: UPower.UPower.displayDevice
    readonly property bool charging: battery.state === UPower.UPowerDeviceState.Charging || battery.state === UPower.UPowerDeviceState.PendingCharge || battery.state === UPower.UPowerDeviceState.FullyCharged
    readonly property bool hasBattery: battery.isLaptopBattery
    readonly property bool horizontalBattery: Theme.config.settings.batteryStyle === "horizontal"

    signal clicked()
    signal right_clicked()

    height: Math.round(Theme.config.panel.height * 0.85)
    width: height

    visible: true

    Component.onCompleted: {
        if (batteryPercent.horizontalBattery) {
            label.anchors.centerIn = batteryPercent
            label.topPadding = -1
            label.rightPadding = Math.round(Theme.config.panel.height * 0.15)
            icon.anchors.centerIn = batteryPercent
        } else {
            label.anchors.left = batteryPercent.left
            label.anchors.verticalCenter = batteryPercent.verticalCenter
            if (label.text.length === 3) {
                label.leftPadding = -Math.round(Theme.config.panel.height * 0.35)
            } else if (label.text.length === 2) {
                label.leftPadding = -Math.round(Theme.config.panel.height * 0.15)
            } else {
                label.leftPadding = Math.round(Theme.config.panel.height * 0.10)
            }

            icon.anchors.right = batteryPercent.right
            icon.anchors.verticalCenter = batteryPercent.verticalCenter
            icon.rightPadding = -Math.round(Theme.config.panel.height * 0.15)
        }
    }

    onChargingChanged: {
        if (batteryPercent.hasBattery) {
            if (!batteryPercent.charging) {
                Hyprland.dispatch('hl.dsp.exec_raw "powerprofilesctl set power-saver"')
            } else if (UPower.PowerProfiles.profile === UPower.PowerProfile.PowerSaver) {
                Hyprland.dispatch('hl.dsp.exec_raw "powerprofilesctl set balanced"')
            }
        }
    }

    Text {
        id: label
        visible: batteryPercent.hasBattery
        font.weight: 600
        font.pixelSize: Math.round(Theme.config.panel.height * 0.45)
        font.family: Theme.textFont

        text: batteryPercent.get_battery_text()
        color: "#1c1c1c"//batteryPercent.get_battery_color()
        z: 1
    }

    Text {
        id: icon
        font.pixelSize: batteryPercent.horizontalBattery ? Theme.config.panel.height + 4 : Math.round(Theme.config.panel.height * 0.75)
        font.family: Theme.iconFont.name

        text: batteryPercent.get_battery_icon()
        color: batteryPercent.get_battery_color()
        z: 0
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenPower"')
            } else {
                parent.parent.popupRequested(batteryPercent)
            }
        }
        cursorShape: Qt.PointingHandCursor
    }




    function get_font_size() {
        if (hasBattery) {
            return 12
        }
        return 16
    }

    function get_battery_font() {
        if (hasBattery) {
            return Theme.textFont
        }
        return Theme.iconFont.name
    }

    function get_battery_text() {
        if (hasBattery) {
            return get_battery_percentage()
        }
        return "N/A"
    }

    function get_battery_icon() {
        if (hasBattery) {
            if (batteryPercent.horizontalBattery) {
                return get_battery_icon_horizontal()
            } else {
                return get_battery_icon_vertical()
            }
        } else {
            if (UPower.PowerProfiles.profile === UPower.PowerProfile.Performance) {
                return "\ue9e4"
            } else if (UPower.PowerProfiles.profile === UPower.PowerProfile.PowerSaver) {
                return "\uec1a"
            } else {
                return "\uf418"
            }
        }
    }

    function get_battery_icon_vertical() {
        if (battery.percentage <= 0.05) {
            // Batt 0
            return "\uebdc"
        } else if (battery.percentage <= 0.15) {
            // Batt 1
            return "\uebd9"
        } else if (battery.percentage <= 0.30) {
            // Batt 2
            return "\uebe0"
        } else if (battery.percentage <= 0.50) {
            // Batt 3
            return "\uebdd"
        } else if (battery.percentage <= 0.75) {
            // Batt 4
            return "\uebe2"
        } else if (battery.percentage <= 0.85) {
            // Batt 5
            return "\uebd4"
        } else if (battery.percentage <= 0.95) {
            // Batt 6
            return "\uebd2"
        } else if (battery.percentage <= 1.0) {
            // Batt Full
            return "\ue1a4"
        }
    }

    function get_battery_icon_horizontal() {
        if (battery.percentage <= 0.05) {
            // Batt 0
            return "\uf30d"
        } else if (battery.percentage <= 0.15) {
            // Batt 1
            return "\uf30c"
        } else if (battery.percentage <= 0.30) {
            // Batt 2
            return "\uf30b"
        } else if (battery.percentage <= 0.50) {
            // Batt 3
            return "\uf30a"
        } else if (battery.percentage <= 0.75) {
            // Batt 4
            return "\uf309"
        } else if (battery.percentage <= 0.85) {
            // Batt 5
            return "\uf308"
        } else if (battery.percentage <= 0.95) {
            // Batt 6
            return "\uf307"
        } else if (battery.percentage <= 1.0) {
            // Batt Full
            return "\uf304"
        }
    }

    function get_battery_percentage() {
        let percent = battery.percentage
        percent *= 100
        if (isVertical) {
            let text = ""
            for (let num of String(Math.round(percent))) { text += String(num) + "\n" }
            return text.trim()// + '%'
        } else {
            return String(Math.round(percent))// + '%'
        }
    }

    function get_battery_color() {
        if (UPower.PowerProfiles.profile === UPower.PowerProfile.Performance) {
            return Theme.colors.blue
        } else if (UPower.PowerProfiles.profile === UPower.PowerProfile.PowerSaver) {
            return Theme.colors.green
        } else {
            if (hasBattery) {
                if (charging) {
                    return Theme.colors.yellow
                // } else if (battery.percentage <= 0.15) {
                //     return Theme.colors.red
                } else if (battery.percentage <= 0.20) {
                    return Theme.colors.red
                }
            }
        }
        return Theme.colors.white
    }

}

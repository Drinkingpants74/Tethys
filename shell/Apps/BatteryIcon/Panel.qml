import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.UPower as UPower
import qs.Universe

Text {
    id: batteryPercent

    readonly property bool isVertical: (Theme.config.panel.position === "left") || (Theme.config.panel.position === "right")

    // height: Math.round(Theme.config.panel.height * 0.85)
    // width: height

    visible: true
    font.weight: 600
    font.pixelSize: get_font_size()
    font.family: get_battery_font()

    text: get_battery_text()
    color: get_battery_color()

    signal clicked()
    signal right_clicked()

    readonly property var battery: UPower.UPower.displayDevice
    readonly property bool hasBattery: battery.isLaptopBattery
    readonly property var powerProfile: UPower.PowerProfiles.profile

//     Text {
//         id: batteryPercent
//         // anchors.fill: parent
//         visible: true
//         font.weight: 600
//         font.pixelSize: root.get_font_size()
//         font.family: root.get_battery_font()
//
//         text: root.get_battery_text()
//         color: root.get_battery_color()
//
//     }


    function get_font_size() {
        if (hasBattery) {
            return 14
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
        return "\u0001"
    }

    function get_battery_percentage() {
        let percent = battery.percentage
        percent *= 100
        if (isVertical) {
            let text = ""
            for (let num of String(Math.round(percent))) { text += String(num) + "\n" }
            return text.trim()// + '%'
        } else {
            return String(Math.round(percent)) + '%'
        }
    }

    function get_battery_color() {
        if (hasBattery) {
            if (battery.percentage <= 0.15) {
                return Theme.colors.red
            } else if (battery.percentage <= 0.25) {
                return Theme.colors.yellow
            }
        }

        if (powerProfile === "Performance") {
            return "#ff0000"
        } else if (powerProfile === "PowerSaver") {
            return "#00ff00"
        }
        else {
            return Theme.colors.text
        }

    }

}

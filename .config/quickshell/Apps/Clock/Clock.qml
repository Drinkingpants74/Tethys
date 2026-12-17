import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Universe

Text {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    readonly property bool isVertical: (Theme.config.panel.position === "left") || (Theme.config.panel.position === "right")
    readonly property string timeForm: String(parse_timeFormat())

    text: Qt.formatDateTime(clock.date, timeForm)
    color: Theme.colors.text
    font.family: Theme.textFont
    font.weight: 600
    font.pixelSize: Math.round(Theme.config.panel.height * 0.65)
    wrapMode: Text.WrapAnywhere

    MouseArea {
        anchors.fill: parent
        onClicked: {
            parent.parent.popupRequested(root)
        }
        cursorShape: Qt.PointingHandCursor
    }

    function parse_timeFormat() {
        if (isVertical) {
            let timeForm = Theme.config.settings.timeFormat.match(/[aA][pP]/)
            if (timeForm != null) { timeForm = "\n\u2015\n" + timeForm }
            else { timeForm = "" }
            return "hh\n\u2015\nmm" + timeForm
        } else {
            return Theme.config.settings.timeFormat
        }
    }

}

pragma ComponentBehavior: Bound

import QtQuick
import QtQml.Models
import Quickshell
import qs.Universe

PopupWindow {
    id: root

    ListModel { id: dayCells }

    property string panelSide: ""
    property var panelWindow: null
    property Item triggerItem: null
    // property var calendarDates: []

    implicitWidth: 340
    implicitHeight: 340

    color: "transparent"
    grabFocus: true
    visible: false

    readonly property string barPosition: (Theme.config.panel?.position) ?? "bottom"

    Component.onCompleted: {
        root.get_edges_and_gravity()
        root.anchor.anchoring.connect(function() {
            if (root.triggerItem && root.panelWindow) {
                root.anchor.rect.width = root.triggerItem.width
                root.anchor.rect.height = root.triggerItem.height

                if (barPosition === "bottom") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y - 8
                } else if (barPosition === "top") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y + 8
                } else if (barPosition === "left") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x + 8
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y
                } else if (barPosition === "right") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x - 8
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y
                }
            }
        })
    }

    onPanelWindowChanged: {
        if (panelWindow) {
            root.anchor.window = panelWindow
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.get_color(Theme.colors.surface)
        border.width: 5
        border.color: Theme.get_color(Theme.colors.base)
        radius: Theme.config.settings.cornerRadius

        Column {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.topMargin: 24
            anchors.bottomMargin: 24
            spacing: 8

            // ---- Date header (large) ----
            Text {
                id: dateHeader
                // anchors.horizontalCenter: parent.horizontalCenter
                // anchors.top: parent.top
                text: Qt.formatDateTime(clock.date, "MMMM d, yyyy")
                color: Theme.colors.text
                font.family: Theme.textFont
                font.pixelSize: 28
                font.weight: Font.Bold
                horizontalAlignment: Text.AlignHCenter
            }

            // ---- Weekday headers ----
            Row {
                // anchors.top: dateHeader.bottom
                // anchors.topMargin: 12
                width: parent.width
                height: 24
                spacing: 0

                Repeater {
                    model: 7
                    delegate: Item {
                        width: parent.width / 7
                        height: 24
                        required property int index

                        Text {
                            anchors.centerIn: parent
                            text: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"][parent.index]
                            color: Theme.colors.text
                            opacity: 0.5
                            font.family: Theme.textFont
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            horizontalAlignment: Text.AlignHCenter
                            // style: Text.Raised
                            // styleColor: "#1c1c1c"
                        }
                    }
                }
            }

            // ---- Day cells grid (7 columns) ----

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                color: Theme.colors.surface
                radius: Theme.config.settings.cornerRadius
                height: 215

                Grid {
                    id: dayGrid
                    // anchors.fill: parent
                    anchors.left: parent.left
                    anchors.right: parent.right
                    columns: 7
                    columnSpacing: 0
                    rowSpacing: 0

                    Repeater {
                        id: dayRep
                        model: {
                            root.updateDayCells()
                            dayCells
                        }
                        // delegate: Item {
                        delegate: Item {
                            required property int index
                            required property int day
                            width: dayGrid.width / 7
                            height: 36
                            property int cellDay: parseInt(day)

                            Text {
                                anchors.centerIn: parent
                                text: cellDay > 0 ? String(cellDay) : ""
                                color: (cellDay > 0 && viewYear === today.getFullYear()
                                            && viewMonth === today.getMonth())
                                       ? (cellDay === today.getDate()
                                              ? Theme.colors.base
                                              : Theme.colors.text)
                                       : "transparent"
                                font.family: Theme.textFont
                                font.pixelSize: 16
                                font.weight: (cellDay > 0 && viewYear === today.getFullYear()
                                                 && viewMonth === today.getMonth()
                                                 && cellDay === today.getDate())
                                             ? Font.Bold : Font.Normal
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }
            }

            // Rebuild cells when the month changes (e.g. at midnight)
            Connections {
                target: clock
                function onDateChanged() { root.updateDayCells() }
            }
        }
    }

    // ---- System Clock ----
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ---- Computed date parts ----
    readonly property int viewYear: clock.date.getFullYear()
    readonly property int viewMonth: clock.date.getMonth()
    readonly property date today: clock.date

    function updateDayCells() {
        dayCells.clear()

        var offset = firstWeekdayOffset(viewYear, viewMonth)
        var totalDays = daysInMonth(viewYear, viewMonth)

        for (var i = 0; i < offset; i++) {
            dayCells.append({"day": 0})
        }
        for (var d = 1; d <= totalDays; d++) {
            dayCells.append({"day": d})
        }
        var remaining = 7 - ((offset + totalDays) % 7)
        if (remaining < 7) {
            for (var j = 0; j < remaining; j++) {
                dayCells.append({"day": 0})
            }
        }
    }


    function firstWeekdayOffset(year, month) {
        var d = new Date(year, month, 1).getDay()
        return d
    }

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate()
    }

    function get_edges_and_gravity() {
        if (root.barPosition === "bottom") {
            root.anchor.edges = Edges.Top
            root.anchor.gravity = Edges.Top
        } else if (root.barPosition === "top") {
            root.anchor.edges = Edges.Bottom
            root.anchor.gravity = Edges.Bottom
        } else if (root.barPosition === "left") {
            root.anchor.edges = Edges.Right
            root.anchor.gravity = Edges.Right
        } else if (root.barPosition === "right") {
            root.anchor.edges = Edges.Left
            root.anchor.gravity = Edges.Left
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.visible = false
    }
}

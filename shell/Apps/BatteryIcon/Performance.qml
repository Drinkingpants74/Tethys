pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower as UPower
import qs.Universe


PopupWindow {
    id: root

    property string panelSide: ""
    property var panelWindow: null
    property Item triggerItem: null

    implicitWidth: 196
    implicitHeight: 74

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

        Row {
            anchors.centerIn: parent
            spacing: 12

            Rectangle {
                implicitHeight: 48
                implicitWidth: 48
                radius: Theme.config.settings.cornerRadius
                color: Theme.colors.green

                Text {
                    anchors.centerIn: parent
                    text: "\uec1a"
                    font.family: Theme.iconFont.name
                    font.pixelSize: 32
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Hyprland.dispatch('hl.dsp.exec_raw "powerprofilesctl set power-saver"')
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Rectangle {
                implicitHeight: 48
                implicitWidth: 48
                radius: Theme.config.settings.cornerRadius
                color: Theme.colors.white

                Text {
                    anchors.centerIn: parent
                    text: "\uf418"
                    font.family: Theme.iconFont.name
                    font.pixelSize: 32
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Hyprland.dispatch('hl.dsp.exec_raw "powerprofilesctl set balanced"')
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Rectangle {
                implicitHeight: 48
                implicitWidth: 48
                radius: Theme.config.settings.cornerRadius
                color: UPower.hasPerformanceProfile ? Theme.colors.blue : Theme.colors.red + "44"

                Text {
                    anchors.centerIn: parent
                    text: "\ue9e4"
                    font.family: Theme.iconFont.name
                    font.pixelSize: 32
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: UPower.hasPerformanceProfile
                    onClicked: Hyprland.dispatch('hl.dsp.exec_raw "powerprofilesctl set performance"')
                    cursorShape: Qt.PointingHandCursor
                }
            }
        }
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

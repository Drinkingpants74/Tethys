pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.Universe

PopupWindow {
    id: root

    property string popupName: "none"
    property string panelSide: ""
    property var panelWindow: null
    property Item triggerItem: null

    color: "transparent"
    grabFocus: false
    implicitHeight: 32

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
        radius: Theme.config.settings.cornerRadius
        color: Theme.get_color(Theme.colors.base)
        border.color: Theme.get_color(Theme.colors.accent)
        border.width: 2

        Text {
            anchors.centerIn: parent
            text: root.popupName
            color: Theme.colors.text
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
}

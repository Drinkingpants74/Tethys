pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.Universe

PopupWindow {
    id: root

    property string panelSide: ""
    property var panelWindow: null
    property Item triggerItem: null
    property QsMenuHandle handler: null
    property QsMenuOpener menu: QsMenuOpener {}

    color: "transparent"
    grabFocus: false
    // implicitHeight: 200
    // implicitWidth: 200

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

    onHandlerChanged: {
        if (handler) {
            root.menu.menu = handler
        }
    }


    Rectangle {
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius
        color: Theme.get_color(Theme.colors.base)
        border.color: Theme.get_color(Theme.colors.accent)
        border.width: 3

        Column {
            spacing: 0
            width: parent.width - 12

            Repeater {
                model: root.menu.children ? root.menu.children.values : []

                Item {
                    required property QsMenuEntry modelData
                    width: parent.width
                    height: modelData.isSeparator ? 1 : 32

                    // Separator
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width - 24
                        height: 1
                        color: Theme.get_color(Theme.colors.accent)
                        // opacity: 0.3
                        visible: modelData.isSeparator
                    }

                    // Menu item
                    Item {
                        anchors.fill: parent
                        visible: !modelData.isSeparator

                        Text {
                            id: label
                            anchors {
                                left: parent.left
                                leftMargin: 12
                                verticalCenter: parent.verticalCenter
                            }
                            text: modelData.text
                            color: Theme.colors.text
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: modelData.enabled
                            onClicked: {
                                if (modelData.hasChildren) {
                                    // Submenu — open nested menu
                                    console.log("Submenu:", modelData.text)
                                } else {
                                    modelData.triggered()
                                }
                            }

                            onHoveredChanged: {
                                if (mouse.containsMouse) { label.color = Theme.colors.text.darker(2) }
                                else { label.color = Theme.colors.text }
                            }
                        }
                    }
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
}

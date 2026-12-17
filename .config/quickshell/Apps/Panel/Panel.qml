import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

import qs.Universe

PanelWindow {
    id: panelRoot

    readonly property bool isVertical: (Theme.config.panel.position === "left") || (Theme.config.panel.position === "right")

    // Anchor: Fill (bool)
    anchors {
        bottom: get_bottom_anchor()
        top: get_top_anchor()
        left: get_left_anchor()
        right: get_right_anchor()
    }
    // Set (-5) on side Windows Touch
    margins {
        top: get_margin("top")
        bottom: get_margin("bottom")
        right: get_margin("right")
        left: get_margin("left")
    }
    implicitHeight: get_height() //(Theme.config.panel?.height) ?? 36
    implicitWidth: get_width() //(Theme.config.panel?.width) ?? 550

    color: "transparent"
    WlrLayershell.namespace: "blurPanel"

    Rectangle {
        id: mainPanelBKG
        anchors.fill: parent
        topLeftRadius: panelRoot.get_corner_radius("top left")
        topRightRadius: panelRoot.get_corner_radius("top right")
        bottomLeftRadius: panelRoot.get_corner_radius("bottom left")
        bottomRightRadius: panelRoot.get_corner_radius("bottom right")
        color: Theme.get_color(Theme.colors.base)
        border.width: 2
        border.color: Theme.colors.accent

        GridLayout {
            id: left
            height: implicitHeight
            width: implicitWidth
            columnSpacing: panelRoot.isVertical ? 8 : 16
            rowSpacing: panelRoot.isVertical ? 8 : 16
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.horizontalCenter: panelRoot.isVertical ? parent.horizontalCenter : undefined
            anchors.verticalCenter: !panelRoot.isVertical ? parent.verticalCenter : undefined
            flow: panelRoot.isVertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            anchors.topMargin: panelRoot.isVertical ? 8 : 0
            anchors.leftMargin: !panelRoot.isVertical ? 8 : 0

            Repeater {
                model: Theme.config.panel?.layout?.left || []

                WidgetLoader {
                    appId: modelData.id
                    panelSide: "left"
                    panelWindow: panelRoot
                    Layout.alignment: Qt.AlignCenter
                }
            }
        }

        GridLayout {
            id: center
            height: implicitHeight
            width: implicitWidth
            columnSpacing: panelRoot.isVertical ? 8 : 16
            rowSpacing: panelRoot.isVertical ? 8 : 16
            anchors.centerIn: parent
            flow: panelRoot.isVertical ? GridLayout.TopToBottom : GridLayout.LeftToRight

            Repeater {
                model: Theme.config.panel?.layout?.center || []

                WidgetLoader {
                    appId: modelData.id
                    panelSide: "center"
                    panelWindow: panelRoot
                }
            }
        }

        GridLayout {
            id: right
            height: implicitHeight
            width: implicitWidth
            columnSpacing: panelRoot.isVertical ? 8 : 16
            rowSpacing: panelRoot.isVertical ? 8 : 16
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.horizontalCenter: panelRoot.isVertical ? parent.horizontalCenter : undefined
            anchors.verticalCenter: !panelRoot.isVertical ? parent.verticalCenter : undefined
            flow: panelRoot.isVertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            anchors.bottomMargin: panelRoot.isVertical ? 8 : 0
            anchors.rightMargin: !panelRoot.isVertical ? 8 : 0

            Repeater {
                model: Theme.config.panel?.layout?.right || []
                Layout.alignment: Qt.AlignHCenter

                WidgetLoader {
                    appId: modelData.id
                    panelSide: "right"
                    panelWindow: panelRoot
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }



    }



    function get_left_anchor() {
        if (Theme.config.panel?.extend) {
            if ((Theme.config.panel?.position === "bottom") ||  (Theme.config.panel?.position === "top")) {
                return true
            }
        }
        if (Theme.config.panel?.position === "left") {
            return true
        } else {
            return false
        }
    }

    function get_right_anchor() {
        if (Theme.config.panel?.extend) {
            if ((Theme.config.panel?.position === "bottom") ||  (Theme.config.panel?.position === "top")) {
                return true
            }
        }
        if (Theme.config.panel?.position === "right") {
            return true
        } else {
            return false
        }
    }

    function get_top_anchor() {
        if (Theme.config.panel?.extend) {
            if ((Theme.config.panel?.position === "left") ||  (Theme.config.panel?.position === "right")) {
                return true
            }
        }
        if (Theme.config.panel?.position === "top") {
            return true
        } else {
            return false
        }
    }

    function get_bottom_anchor() {
        if (Theme.config.panel?.extend) {
            if ((Theme.config.panel?.position === "left") ||  (Theme.config.panel?.position === "right")) {
                return true
            }
        }
        if (Theme.config.panel?.position === "bottom") {
            return true
        } else {
            return false
        }
    }

    function get_margin(position) {
        let marg = !Theme.config.panel.float ? 0 : 5
        if ((position === "bottom") && (Theme.config.panel?.position === "top")) {
            return -marg
        } else if ((position === "top") && (Theme.config.panel?.position === "bottom")) {
            return -marg
        } else if ((position === "right") && (Theme.config.panel?.position === "left")) {
            return -marg
        } else if ((position === "left") && (Theme.config.panel?.position === "right")) {
            return -marg
        } else {
            return marg
        }
    }

    function get_corner_radius(position) {
        let radius = (Theme.config.settings?.cornerRadius) ?? 8

        if (!Theme.config.panel.float) {
            return is_touching_side(Theme.config.panel.position, position, radius)
        } else {
            return radius
        }
    }

    function is_touching_side(panelPos, anchorPos, radius) {
        let anchorSides = anchorPos.split(" ")
        if ((panelPos === "bottom") || (panelPos === "top")) {
            if (panelPos === anchorSides[0]) {
                return 0
            } else {
                return radius
            }
        } else {
            if (panelPos === anchorSides[1]) {
                return 0
            } else {
                return radius
            }
        }
    }

    function get_width() {
        if ((Theme.config.panel.position === "bottom") || (Theme.config.panel.position === "top")) {
            return Theme.config.panel.width
        } else {
            return Theme.config.panel.height
        }
    }

    function get_height() {
        if ((Theme.config.panel.position === "bottom") || (Theme.config.panel.position === "top")) {
            return Theme.config.panel.height
        } else {
            return Theme.config.panel.width
        }
    }



}

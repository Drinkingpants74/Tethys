import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.DBusMenu
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.Universe

import "." as Local

Row {
    id: root


    property Item triggerItem: null
    property var panelWindow: null

    readonly property string barPosition: (Theme.config.panel?.position) ?? "bottom"
    readonly property bool isVertical: (barPosition === "left") || (barPosition === "right")
    readonly property int iconSize: Math.round(Theme.config.panel.height * 0.65)

    // System tray model — reactive to D-Bus StatusNotifier items
    readonly property var systray: SystemTray.items

    signal clicked()
    signal right_clicked()

    // Container — only visible if there are tray items
    visible: true//systray.length > 0

    Repeater {
        model: systray

        Item {
            id: iconWrapper
            width: iconSize
            height: iconSize

            property var trayItem: modelData
            property bool iconHovered: false

            // Icon source — StatusNotifierItem icon can be:
            //   • an icon name (resolved via theme)
            //   • an absolute file path
            //   • a base64-encoded image
            //   • a file:// URI
            property string iconSource: {
                const raw = trayItem.icon
                if (!raw) return ""
                if (raw.startsWith("file://")) return raw
                if (raw.startsWith("/")) return "file://" + raw
                // return "image://icon/" + raw
                return raw
            }

            IconImage {
                id: trayIcon
                // anchors.centerIn: parent
                anchors.fill: parent
                source: parent.iconSource
                asynchronous: true
                opacity: trayItem.status === Status.NeedsAttention ? 1.0 : 0.85
            }

            // Status indicator dot (NeedsAttention)
            Rectangle {
                anchors.top: parent.top
                anchors.right: parent.right
                width: 6
                height: 6
                radius: 3
                color: Theme.colors.red
                visible: trayItem.status === Status.NeedsAttention

                NumberAnimation on opacity {
                    running: visible
                    to: 0.3
                    duration: 400
                    easing.type: Easing.InOutSine
                    loops: Animation.Infinite
                }
            }

            Local.CustomTip {
                popupName: trayItem.tooltipTitle || trayItem.title
                triggerItem: iconWrapper
                panelWindow: root.panelWindow
                visible: iconHovered && trayItem.title !== ""
            }

            Local.TrayMenu {
                id: trayMenu
                handler: trayItem.menu
                triggerItem: iconWrapper
                panelWindow: root.panelWindow
                visible: false
            }

            MouseArea {
                id: trayIconMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton

                onHoveredChanged: { iconHovered = trayIconMouse.containsMouse }

                onClicked: {
                    if (trayMenu.visible) {
                        trayMenu.visible = false
                        return
                    }
                    if (trayItem.hasMenu) {
                        trayMenu.visible = true
                    }
                }

                cursorShape: Qt.PointingHandCursor
            }
        }
    }
}

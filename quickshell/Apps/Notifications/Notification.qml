import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import qs.Universe
import qs.Widgets as Widgets

// Reusable notification item. NOT a PanelWindow — can be stacked in a column.
// Use inside a PanelWindow's content area or as an inline component.
Item {
    id: root

    // Public properties — set by the parent
    property string title: ""
    property string body: ""
    property string appName: ""
    property string summary: ""
    property string sourceIcon: ""
    property int notifId: 0
    property var notifObject: null
    property int dismissTimeout: 5000

    // Auto-dismiss timer
    Timer {
        id: dismissTimer
        interval: root.dismissTimeout
        running: true
        repeat: false
        onTriggered: {
            if (root.notifObject && !root.notifObject.closed) {
                root.closeNotification()
            }
        }
    }

    function closeNotification() {
        dismissTimer.stop()
        if (root.notifObject && !root.notifObject.closed) {
            root.notifObject.dismiss()
        }
    }

    // Container: a rounded rectangle with border
    Rectangle {
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius || 8
        border.width: 2
        border.color: Theme.get_color(Theme.colors.accent)
        color: Theme.get_color(Theme.colors.base)
    }

    // Title
    Text {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 10
        anchors.topMargin: 6

        text: root.title || root.summary || root.appName || "Notification"
        color: Theme.get_color(Theme.colors.text)
        font.pixelSize: 16
        font.weight: Font.Bold
        elide: Text.ElideMiddle
        wrapMode: Text.Wrap
    }

    // Body
    Text {
        anchors.top: title.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10

        text: root.body
        color: Theme.get_color(Theme.colors.text)
        font.pixelSize: 13
        elide: Text.ElideMiddle
        wrapMode: Text.Wrap
    }

    // Close button (top-right)
    Text {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 8
        anchors.topMargin: 4

        text: "✕"
        color: Theme.get_color(Theme.colors.accent)
        font.pixelSize: 14
        font.weight: Font.Bold

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeNotification()
        }
    }

    // Click the notification body to dismiss
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: root.closeNotification()
    }

    // Populate from NotificationManager's notification object
    Component.onCompleted: {
        if (root.notifObject) {
            root.title = root.notifObject.summary || ""
            root.body = root.notifObject.body || ""
            root.appName = root.notifObject.appName || ""
            root.summary = root.notifObject.summary || ""
            root.notifId = root.notifObject.id
            root.sourceIcon = root.notifObject.icon || ""
        }
    }
}

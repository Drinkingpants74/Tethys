pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.Universe

// Notification service singleton. Collects incoming notifications from the
// D-Bus org.freedesktop.Notifications interface and displays them as a stack
// of notification widgets in the bottom-right area of the screen.
//
// Import this module (qs.Apps.Notifications) and connect to the signals below
// if you need to react to notifications programmatically.

Singleton {
    id: root

    // ---- Signals ----

    /// Emitted when a new notification arrives. Parameter `notification` is the
    /// Notification object.
    signal notificationReceived(var notification)

    /// Emitted when a notification is dismissed / closed. Parameters:
    /// `id` (int) – the notification ID
    /// `reason` (NotificationCloseReason) – why it was closed
    signal notificationClosed(int id, var reason)

    /// Emitted when a notification action is invoked. Parameters:
    /// `id` (int) – the notification ID
    /// `actionKey` (string) – the action identifier
    signal actionInvoked(int id, string actionKey)

    // ---- Internal tracking ----

    // The NotificationServer is the built-in Quickshell service that owns the
    // org.freedesktop.Notifications D-Bus name. Its trackedNotifications
    // property gives us the current set of active notifications.
    readonly property var notificationServer: NotificationServer

    // Displayed notifications — our own list that the UI Repeater binds to.
    property list<var> displayedNotifications: []

    readonly property list<var> activeNotifications: displayedNotifications

    /// Count of currently displayed notifications.
    readonly property int activeNotificationCount: displayedNotifications.length

    // ---- Capabilities ----

    readonly property list<string> capabilities: {
        if (!notificationServer) return []
        const caps = []
        if (notificationServer.persistenceSupported) caps.push("persistence")
        if (notificationServer.bodySupported) caps.push("body")
        if (notificationServer.bodyMarkupSupported) caps.push("body-markup")
        if (notificationServer.bodyHyperlinksSupported) caps.push("body-hyperlinks")
        if (notificationServer.bodyImagesSupported) caps.push("body-images")
        if (notificationServer.imageSupported) caps.push("icon-static")
        if (notificationServer.inlineReplySupported) caps.push("inline-reply")
        if (notificationServer.actionsSupported) caps.push("actions")
        if (notificationServer.actionIconsSupported) caps.push("action-icons")
        return caps
    }

    // ---- Handlers ----

    // Called whenever trackedNotifications changes — sync server state to
    // our displayedNotifications list and forward signals.
    onNotificationReceived: {
        const model = notificationServer.trackedNotifications
        if (!model) return

        // Build set of currently server-tracked IDs
        const serverIds = []
        for (let i = 0; i < model.count; i++) {
            serverIds.push(model.get(i).id)
        }

        // Add any new server notifications to the display list
        for (let i = 0; i < model.count; i++) {
            const notif = model.get(i)
            // Check if already in our display list
            let found = false
            for (let j = 0; j < displayedNotifications.length; j++) {
                if (displayedNotifications[j].id === notif.id) {
                    found = true
                    break
                }
            }
            if (!found) {
                displayedNotifications.push(notif)
            }
            notificationReceived(notif)
        }
    }

    // Called when a notification closes (expired, dismissed, clicked)
    function onClosed(notif) {
        notificationClosed(notif.id, notif.closed)
        root.removeNotification(notif.id)
    }

    // Called when a notification action is invoked
    function onActionInvoked(id, actionKey) {
        actionInvoked(id, actionKey)
    }

    // Called for inline reply
    function onNotificationReplied(id, replyText) {
        console.log("Notification", id, "replied with:", replyText)
    }

    // ---- Convenience accessors ----

    /// Find a notification by its D-Bus ID
    function findNotification(id) {
        const model = notificationServer.trackedNotifications
        for (let i = 0; i < model.count; i++) {
            if (model.get(i).id === id) {
                return model.get(i)
            }
        }
        return null
    }

    /// Dismiss a tracked notification by ID
    function dismissNotification(id) {
        const notif = findNotification(id)
        if (notif) {
            notif.dismiss()
        }
    }

    /// Expire a notification by ID
    function expireNotification(id) {
        const notif = findNotification(id)
        if (notif) {
            notif.expire()
        }
    }

    /// Add a notification to the display list (for programmatic/test use).
    function addNotification(notification) {
        displayedNotifications.push(notification)
    }

    /// Remove a notification from the display list by ID.
    function removeNotification(id) {
        for (let i = 0; i < displayedNotifications.length; i++) {
            if (displayedNotifications[i].id === id) {
                displayedNotifications.splice(i, 1)
                break
            }
        }
    }

    // ---- Display ----

    // Single PanelWindow that stacks notification widgets vertically.
    // The Repeater is driven by activeNotifications, so notifications appear
    // automatically as they arrive and disappear when dismissed.
    PanelWindow {
        id: notifPanel
        visible: root.activeNotificationCount > 0
        focusable: false
        color: "transparent"
        exclusiveZone: 0

        anchors.bottom: true
        margins.bottom: 80

        // Click-through mask
        mask: Region {}

        implicitWidth: 400

        // Column of notification cards
        Column {
            anchors.fill: parent
            spacing: 8

            Repeater {
                model: root.activeNotifications

                Rectangle {
                    width: 400
                    height: 64
                    radius: Theme.config.settings.cornerRadius || 8
                    border.width: 2
                    border.color: Theme.get_color(Theme.colors.accent)
                    color: Theme.get_color(Theme.colors.base)

                    implicitHeight: 64

                    property var notif: modelData

                    visible: notif !== null

                    // Title
                    Text {
                        id: title
                        objectName: "notifTitle"
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: titleBtn.left
                        anchors.margins: 10
                        anchors.topMargin: 6

                        text: notif ? notif.summary || "" : ""
                        color: Theme.get_color(Theme.colors.text)
                        font.pixelSize: 16
                        font.weight: Font.Bold
                        elide: Text.ElideMiddle
                        wrapMode: Text.Wrap
                    }

                    // Body
                    Text {
                        objectName: "notifBody"
                        anchors.top: title.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 10

                        text: notif ? notif.body || "" : ""
                        color: Theme.get_color(Theme.colors.text)
                        font.pixelSize: 13
                        elide: Text.ElideMiddle
                        wrapMode: Text.Wrap
                    }

                    // Close button (top-right)
                    Text {
                        id: titleBtn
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
                            acceptedButtons: Qt.LeftButton
                            onClicked: {
                                if (!notif.closed) notif.dismiss()
                                root.removeNotification(notif.id)
                            }
                        }
                    }

                    // Click the notification body to dismiss
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton
                        onClicked: {
                            if (!notif.closed) notif.dismiss()
                            root.removeNotification(notif.id)
                        }
                    }

                    // Auto-dismiss timer
                    Timer {
                        id: dismissTimer
                        interval: 5000
                        running: true
                        repeat: false
                        onTriggered: {
                            if (!notif.closed) notif.dismiss()
                            root.removeNotification(notif.id)
                        }
                    }
                }
            }
        }
    }
}

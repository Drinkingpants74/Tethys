pragma Singleton
import QtQuick
import Quickshell.Services.Notifications

// Notification service singleton. Collects incoming notifications from the
// D-Bus org.freedesktop.Notifications interface and fires signals that GUI
// widgets can connect to for displaying notifications.
//
// Import this module (qs.Apps.Notifcations) and connect to the signals below.

Singleton {
    id: root

    // ---- Signals ----

    /// Emitted when a new notification arrives. Parameter `notification` is the
    /// Notification object.
    signal notificationReceived(var notification)

    /// Emitted when a notification is dismissed / closed. Parameters:
    /// `id` (uint) – the notification ID
    /// `reason` (NotificationCloseReason) – why it was closed
    signal notificationClosed(uint id, var reason)

    /// Emitted when a notification action is invoked. Parameters:
    /// `id` (uint) – the notification ID
    /// `actionKey` (string) – the action identifier
    signal actionInvoked(uint id, string actionKey)

    // ---- Internal tracking ----

    // The NotificationServer is the built-in Quickshell service that owns the
    // org.freedesktop.Notifications D-Bus name. Its trackedNotifications
    // property gives us the current set of active notifications.
    readonly property var notificationServer: NotificationServer

    /// List of currently tracked (active) notifications.
    readonly property list<var> activeNotifications: {
        const model = notificationServer.trackedNotifications
        const list = []
        for (let i = 0; i < model.count; i++) {
            list.push(model.get(i))
        }
        return list
    }

    /// Count of currently active notifications.
    readonly property int activeNotificationCount: notificationServer.trackedNotifications.count

    // ---- Capabilities ----

    readonly property list<string> capabilities: {
        if (notificationServer.persistenceSupported) capabilities.push("persistence")
        if (notificationServer.bodySupported) capabilities.push("body")
        if (notificationServer.bodyMarkupSupported) capabilities.push("body-markup")
        if (notificationServer.bodyHyperlinksSupported) capabilities.push("body-hyperlinks")
        if (notificationServer.bodyImagesSupported) capabilities.push("body-images")
        if (notificationServer.imageSupported) capabilities.push("icon-static")
        if (notificationServer.inlineReplySupported) capabilities.push("inline-reply")
        if (notificationServer.actionsSupported) capabilities.push("actions")
        if (notificationServer.actionIconsSupported) capabilities.push("action-icons")
        return capabilities
    }

    // ---- Handlers ----

    // Called whenever trackedNotifications changes
    onTrackedNotificationsChanged: {
        const model = notificationServer.trackedNotifications
        for (let i = 0; i < model.count; i++) {
            const notif = model.get(i)
            notificationReceived(notif)
        }
    }

    // Called when a notification closes (expired, dismissed, clicked)
    function onClosed(notif) {
        notificationClosed(notif.id, notif.closed)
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
}

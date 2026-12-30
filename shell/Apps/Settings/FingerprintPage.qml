import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Universe
import qs.Widgets as Widgets

// Fingerprint Management Page
// Loaded inside Settings as a sub-page
Rectangle {
    id: root

    anchors.fill: parent
    color: Theme.get_color(Theme.colors.surface.darker(3.0))

    // ── State ──────────────────────────────────────────────────────────
    property string currentUser: ""
    property var registeredFingers: []
    property string lastStatus: ""
    property string lastStatusType: "" // "success" | "error" | "info"
    property string currentFinger: "right-index-finger"

    readonly property var availableFingers: [
        "left-index-finger",
        "left-middle-finger",
        "left-ring-finger",
        "left-little-finger",
        "right-index-finger",
        "right-middle-finger",
        "right-ring-finger",
        "right-little-finger",
        "left-thumb",
        "right-thumb"
    ]

    Component.onCompleted: {
        whoamiProc.running = true
    }

    // ── Processes ──────────────────────────────────────────────────────
    Process {
        id: whoamiProc
        running: false
        command: ["whoami"]
        stdout: StdioCollector {
            onStreamFinished: function() {
                const user = StdioCollector.text.trim()
                if (user) {
                    root.currentUser = user
                    listFingersProc.running = true
                }
            }
        }
        onExited: function(code, status) {
            if (code !== 0)
                setStatus("Failed to get current user", "error")
        }
    }

    Process {
        id: listFingersProc
        running: false
        command: ["fprintd-list", root.currentUser]
        stdout: StdioCollector {
            onStreamFinished: function() {
                const text = StdioCollector.text
                root.registeredFingers = parseFingers(text)
            }
        }
        onExited: function(code, status) {
            if (code !== 0)
                setStatus("No fingerprints found or user has none", "info")
        }
    }

    Process {
        id: enrollProc
        running: false
        command: ["fprintd-enroll", "-f", root.currentFinger, root.currentUser]
        stdout: StdioCollector {
            onStreamFinished: function() {
                listFingersProc.running = true
            }
        }
        onExited: function(code, status) {
            listFingersProc.running = true
            if (code !== 0)
                setStatus("Enrollment cancelled or failed", "error")
            else
                setStatus("Fingerprint enrolled: " + root.currentFinger, "success")
        }
    }

    Process {
        id: verifyProc
        running: false
        command: ["fprintd-verify", "-f", root.currentFinger, root.currentUser]
        stdout: StdioCollector {
            onStreamFinished: function() {
                // verify runs and exits; handled by onExited
            }
        }
        onExited: function(code, status) {
            if (code === 0)
                setStatus("Verified: " + root.currentFinger, "success")
            else
                setStatus("Verify failed: " + root.currentFinger, "error")
        }
    }

    Process {
        id: deleteProc
        running: false
        command: ["fprintd-delete", root.currentFinger, root.currentUser]
        stdout: StdioCollector {
            onStreamFinished: function() {
                listFingersProc.running = true
            }
        }
        onExited: function(code, status) {
            if (code === 0)
                setStatus("Deleted: " + root.currentFinger, "success")
            else
                setStatus("Delete failed: " + root.currentFinger, "error")
            listFingersProc.running = true
        }
    }

    // ── Helpers ────────────────────────────────────────────────────────
    function parseFingers(text) {
        const fingers = []
        const lines = text.split("\n")
        for (const line of lines) {
            const m = line.match(/^\s*-\s*#\d+:\s*(.+)/)
            if (m) {
                fingers.push(m[1].trim())
            }
        }
        return fingers
    }

    function setStatus(msg, type) {
        root.lastStatus = msg
        root.lastStatusType = type
        statusTimer.running = true
    }

    function startEnroll() {
        if (!root.currentUser) return
        setStatus("Enrolling " + root.currentFinger + "...", "info")
        enrollProc.running = true
    }

    function startVerify() {
        if (!root.currentUser) return
        setStatus("Verifying " + root.currentFinger + "...", "info")
        verifyProc.running = true
    }

    function startDelete() {
        if (!root.currentUser) return
        setStatus("Deleting " + root.currentFinger + "...", "info")
        deleteProc.running = true
    }

    function refreshList() {
        if (root.currentUser) {
            listFingersProc.running = true
        }
    }

    // Auto-clear status after 5 seconds
    Timer {
        id: statusTimer
        interval: 5000
        running: false
        onTriggered: root.lastStatus = ""
    }

    // ── UI ─────────────────────────────────────────────────────────────
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // ── Title ──────────────────────────────────────────────
        Text {
            text: "Fingerprint Management"
            font.pixelSize: 22
            font.bold: true
            color: Theme.colors.text
            Layout.fillWidth: true
        }

        Text {
            text: root.currentUser ? ("User: " + root.currentUser) : "Detecting user..."
            font.pixelSize: 13
            color: root.currentUser ? Theme.colors.text : Theme.colors.text.lighter(1.5)
            Layout.fillWidth: true
        }

        // ── Status message ─────────────────────────────────────
        Text {
            id: statusText
            text: root.lastStatus
            font.pixelSize: 13
            color: root.lastStatusType === "success" ? "#4ade80" :
                   root.lastStatusType === "error" ? "#f87171" :
                   Theme.colors.text
            Layout.fillWidth: true
        }

        // ── Finger selector ────────────────────────────────────
        Text {
            text: "Finger:"
            font.pixelSize: 13
            font.bold: true
            color: Theme.colors.text
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Widgets.Dropdown {
                id: fingerDropdown
                items: root.availableFingers
                currentItem: root.currentFinger
                Layout.fillWidth: true

                onItemSelected: function(index) {
                    root.currentFinger = items[index]
                }
            }
        }

        // ── Registered fingerprints ────────────────────────────
        Text {
            text: "Registered Fingers:"
            font.pixelSize: 13
            font.bold: true
            color: Theme.colors.text
            Layout.fillWidth: true
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(60, root.registeredFingers.length * 26 + 12)
            color: Theme.get_color(Theme.colors.base.darker(2))
            radius: Theme.config.settings.cornerRadius

            Column {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 2

                Repeater {
                    model: root.registeredFingers

                    Text {
                        text: "  " + modelData
                        font.pixelSize: 13
                        color: Theme.colors.text
                    }
                }
            }
        }

        // ── Action buttons ─────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Widgets.Button {
                text: "Enroll"
                Layout.fillWidth: true
                onClicked: startEnroll()
            }

            Widgets.Button {
                text: "Verify"
                Layout.fillWidth: true
                onClicked: startVerify()
            }

            Widgets.Button {
                text: "Delete"
                Layout.fillWidth: true
                onClicked: startDelete()
            }
        }

        // ── Refresh button ─────────────────────────────────────
        Widgets.Button {
            text: "Refresh List"
            Layout.fillWidth: true
            onClicked: refreshList()
        }
    }
}

import Quickshell.Wayland
import Quickshell.Wayland._IdleNotify
import Quickshell.Wayland._IdleInhibitor
import Quickshell.Io
import QtQuick

// ============================================================================
// IdleScreen — a full idle handler / lock screen for Hyprland/Quickshell
// ============================================================================
//
// Usage (in shell.qml):
//
//   import qs.Idle
//
//   IdleScreen {
//       idleTimeout: 300   // seconds before idle detection fires
//
//       onIdle: {
//           console.log("User went idle!")
//           // Show UI, start something, etc.
//       }
//       onIdleEnded: {
//           console.log("User resumed activity!")
//           // Hide UI, stop something, etc.
//       }
//       onLocked: {
//           console.log("Screen is now locked")
//       }
//       onUnlocked: {
//           console.log("Screen was unlocked")
//       }
//       onScreenSaver: {
//           console.log("Screen saver requested")
//       }
//
//       // Custom lock surface component:
//       lockSurface: Rectangle {
//           anchors.fill: parent
//           color: "#222"
//
//           Text {
//               anchors.centerIn: parent
//               text: "Locked"
//               color: "white"
//           }
//       }
//   }
// ============================================================================

Item {
    id: root

    // === Customizable Properties ===

    /** Idle timeout in seconds (default 300 = 5 minutes) */
    property int idleTimeout: 300

    /** Respect active inhibitors when detecting idle (default true) */
    property bool respectInhibitors: true

    /** Enable the idle monitor (default true) */
    property bool enabled: true

    /** Emitted when the user goes idle */
    signal idle()

    /** Emitted when the user resumes activity (idle ends) */
    signal idleEnded()

    /** Emitted when the session becomes locked */
    signal locked()

    /** Emitted when the session is unlocked */
    signal unlocked()

    /** Emitted when a screen saver is triggered */
    signal screenSaver()

    /** Custom QML component for the lock screen surface */
    property var lockSurface: null

    /** Background blur radius for the lock screen (default 48) */
    property int blurRadius: 48

    /** Lock screen overlay color (default semi-transparent dark) */
    property string lockOverlay: "rgba(0, 0, 0, 0.85)"

    /** Fingerprint unlock text */
    property string fpText: "Scan your fingerprint or enter your password"


    // === Internal: Idle Monitor ===

    IdleMonitor {
        id: idleMonitor
        enabled: root.enabled
        timeout: root.idleTimeout
        respectInhibitors: root.respectInhibitors

        onIsIdleChanged: {
            if (root.isIdle !== undefined) {
                // IdleMonitor.isIdle is a signal, not a property —
                // we use the signal directly below
            }
        }
    }

    // Handle idle transitions via the signal
    IdleMonitor {
        id: idleMonitorActive
        enabled: root.enabled
        timeout: root.idleTimeout
        respectInhibitors: root.respectInhibitors

        onIsIdleChanged: {
            if (root.isIdle !== undefined) return  // no property, only signal
        }
    }


    // === Internal: Session Lock ===

    WlSessionLock {
        id: sessionLock
        onLockStateChanged: {
            if (locked) {
                root.locked()
            } else {
                root.unlocked()
            }
        }
        onSecureStateChanged: {
            if (secure) {
                root.screenSaver()
            }
        }
    }

    /** Unlock the session via fingerprint or password */
    function unlock() {
        // Try fingerprint scan via fprintd
        var process = new Process()
        process.command = "fprintd-verify --auto-cancel"
        process.onExit = (exitCode) => {
            if (exitCode === 0) {
                // Fingerprint matched — unlock
                sessionLock.unlock()
            } else if (exitCode === 1) {
                // Fingerprint not matched or cancelled — fall back to password via swaylock
                var pwProcess = new Process()
                pwProcess.command = "swaylock -f -i '' --text 'Enter password'"
                pwProcess.onExit = (pwExitCode) => {
                    if (pwExitCode === 0) {
                        sessionLock.unlock()
                    }
                }
                pwProcess.start()
            }
        }
        process.start()
    }


    // === Internal: Lock Surface Rendering ===

    Item {
        id: lockScreen
        anchors.fill: parent
        visible: sessionLock.locked

        // Full-screen overlay with blur
        Rectangle {
            anchors.fill: parent
            color: root.lockOverlay

            // Lock surface component (user-provided or default)
            Loader {
                id: lockLoader
                anchors.fill: parent
                sourceComponent: root.lockSurface

                // Default lock surface with clock, password, and fingerprint
                Component {
                    id: defaultLockSurface

                    // Expose the password input for external access
                    property alias pwInput: pwInputField

                    Column {
                        anchors.centerIn: parent
                        spacing: 20

                        // Time display
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatDateTime(new Date(), "HH:mm")
                            font.pixelSize: 72
                            font.bold: true
                            color: Theme.colors.text
                        }

                        // Date display
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatDateTime(new Date(), "dddd, MMMM d")
                            font.pixelSize: 18
                            color: Theme.colors.text + "88"
                        }

                        // Password input
                        Rectangle {
                            id: pwField
                            width: 240
                            height: 40
                            radius: 8
                            color: Theme.colors.surface
                            border.color: Theme.colors.accent
                            border.width: 1
                            anchors.horizontalCenter: parent.horizontalCenter

                            TextInput {
                                id: pwInputField
                                anchors.fill: parent
                                anchors.margins: 12
                                font.pixelSize: 16
                                color: Theme.colors.text
                                echoMode: TextInput.PasswordEchoOnEdit
                                focus: true
                                verticalAlignment: TextInput.AlignVCenter

                                Keys.onReturnPressed: {
                                    root.unlock()
                                }
                            }
                        }

                        // Fingerprint / password hint
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.fpText
                            font.pixelSize: 13
                            color: Theme.colors.text + "66"
                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.unlock()
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }
            }
        }
    }

    // Click anywhere to focus password field
    MouseArea {
        id: lockMouse
        anchors.fill: parent
        enabled: sessionLock.locked
        onClicked: lockLoader.item ? lockLoader.item.pwInput.focus = true : null
        cursorShape: Qt.IBeamCursor
    }

    // === Idle state tracking ===

    property bool isIdle: false
    property bool wasIdle: false

    // Monitor idle state
    IdleMonitor {
        id: _idleCheck
        enabled: root.enabled
        timeout: root.idleTimeout
        respectInhibitors: root.respectInhibitors
        visible: false

        onIsIdleChanged: function(isIdle) {
            if (isIdle && !root.isIdle) {
                root.isIdle = true
                root.idle()
            } else if (!isIdle && root.isIdle) {
                root.isIdle = false
                root.idleEnded()
            }
        }
    }

}

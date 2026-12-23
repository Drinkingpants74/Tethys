pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Wayland._IdleNotify
import Quickshell.Wayland._IdleInhibitor
import Quickshell.Io
import qs.Universe
import qs.Apps.Polkit

Singleton {
    id: root

    property bool sessionLocked: false
    property bool displayOff: false

    property int idleTime: Theme.config.settings?.idleTime ?? 20

    onSessionLockedChanged: {
        if ((screensaver.active) && (screensaver.item)) {
            screensaver.item.sessionLocked = root.sessionLocked
        }
    }

    // PAM Connection for Unlock
    Connections {
        target: PAMService

        function onAuthenticated() {
            // Unlock and Destroy Screensaver
            if (screensaver.active) {
                screensaver.item.set_unlocked()
                root.sessionLocked = false
                screensaver.active = false
            }
        }

        function onFailed(reason) {
            console.log("PAM LOGIN: FAIL")
            // if (screensaver.active) {
            //     PAMService.stop() // Kill Old Check
            //     PAMService.start()
            // }
        }
    }

    // ScreenSaver - Load and Unload as Needed
    Loader {
        id: screensaver
        anchors.fill: parent
        active: false
        source: "ScreenSaver.qml"

        onActiveChanged: {
            if ((item) && (active)) {
                Qt.callLater(function() {
                    if (screensaver.active && screensaver.item) {
                        screensaver.item.set_locked()
                    }
                })
                lockoutTimer.interval = (Theme.config.settings.lockTime * 1000) + 1
                lockoutTimer.start()
            }
        }

        function passPassword(text) {
            PAMService.getPassword(text)
        }
    }

    // Idle Checker -
    IdleMonitor {
        id: idleCheck
        timeout: idleTime

        onTimeoutChanged: {
            enabled = false
            enabled = true
        }

        onIsIdleChanged: {
            if (isIdle) {
                console.log("SCREENSAVER: ON")
                screensaver.active = true
            } else {
                if (root.displayOff) {
                    root.turnon_display()
                }
                if (!root.sessionLocked) {
                    console.log("SCREENSAVER: OFF")
                    if ((screensaver.active) && (screensaver.item)) {
                        screensaver.item.set_unlocked()
                    }
                    screensaver.active = false
                }
            }
        }
    }

    // Idle Checker - Display
    IdleMonitor {
        id: displayIdleCheck
        timeout: 25
        enabled: root.sessionLocked
        onIsIdleChanged: {
            if ((isIdle) && (!root.displayOff)) {
                root.turnoff_display()
            }
        }
    }

    // Session Lock Timer
    Timer {
        id: lockoutTimer
        repeat: false
        onTriggered: {
            if (screensaver.active) {
                Qt.callLater(function() {
                    if (screensaver.active && screensaver.item) {
                        root.sessionLocked = true
                        PAMService.start()
                        PAMService.startFingerprint()
                    }
                })
            }
        }
    }


    // Session Lock Timer
    Timer {
        id: suspendTimer
        interval: 60
        repeat: false
        onTriggered: {
            if ((screensaver.active) && (root.displayOff)) {
                Hyprland.dispatch('hl.dsp.exec_raw "systemctl suspend"')
            }
        }
    }


    function turnoff_display() {
        Hyprland.dispatch('hl.dsp.dpms "off"')
        root.displayOff = true
        PAMService.stop()
        suspendTimer.start()
    }

    function turnon_display() {
        suspendTimer.stop()
        Hyprland.dispatch('hl.dsp.dpms "on"')
        root.displayOff = false
        PAMService.start()
        PAMService.startFingerprint()
    }

    // Lid Overrides
    function lid_closed() {
        console.log("DISPLAY: CLOSED")
        idleCheck.enabled = false
        displayIdleCheck.enabled = false
        lockoutTimer.stop()

        screensaver.active = true
        sessionLocked = true
        Hyprland.dispatch('hl.dsp.dpms "off"')
        root.displayOff = true
        PAMService.stop()
    }

    function lid_opened() {
        console.log("DISPLAY: OPEN")
        idleCheck.enabled = true
        displayIdleCheck.enabled = true

        Hyprland.dispatch('hl.dsp.dpms "on"')
        root.displayOff = false
        PAMService.start()
        PAMService.startFingerprint()
    }

}

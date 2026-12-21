pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

/**
 * Brightness service using brightnessctl.
 * Provides per-screen monitors that track and control backlight brightness,
 * backed by Hyprland.monitors for live monitor list and per-monitor positioning.
 *
 * Usage:
 *   BrightnessService.brightness      // current brightness (0..1)
 *   BrightnessService.setBrightness(value) // set global brightness
 *   BrightnessService.increaseBrightness()
 *   BrightnessService.decreaseBrightness()
 *
 * Connect to BrightnessService.brightnessUpdated() to react to changes.
 */
Singleton {
    id: root

    signal brightnessUpdated()

    /** List of BrightnessMonitor components, one per Hyprland monitor. */
    readonly property var monitors: Hyprland.monitors

    /** Current brightness as a value in [0, 1]. */
    property real brightness: _currentBrightness

    /**
     * Get the BrightnessMonitor for the focused (active) monitor.
     */
    function focusedMonitor() {
        for (var i = 0; i < monitors.length; i++) {
            const m = monitors.get(i)
            if (m.focused)
                return getOrCreateBrightnessMonitor(m)
        }
        // Fallback: return the first monitor
        if (monitors.length > 0)
            return getOrCreateBrightnessMonitor(monitors.get(0))
        return null
    }

    /**
     * Increase brightness by a small step (~5%).
     */
    function increaseBrightness() {
        setBrightness(Math.min(1, _currentBrightness + 0.05))
    }

    /**
     * Decrease brightness by a small step (~5%).
     */
    function decreaseBrightness() {
        setBrightness(Math.max(0, _currentBrightness - 0.05))
    }


    /**
     * Set brightness to an absolute value [0, 1].
     */
    function setBrightness(value) {
        value = Math.max(0, Math.min(1, value))
        const pct = Math.round(value * 100)
        const setVal = pct === 0 ? "1" : (pct + "%")
        setProc.command = ["brightnessctl", "--class", "backlight", "s", setVal, "--quiet"]
        setProc.running = true
        brightnessUpdated()  // tell OSD to show immediately
    }

    // ------------------------------------------------------------------------
    // Mapping: HyprlandMonitor -> BrightnessMonitor
    // ------------------------------------------------------------------------
    property var _monitorMap: ({})

    function getOrCreateBrightnessMonitor(hyprlandMonitor) {
        const key = hyprlandMonitor.name
        if (_monitorMap[key] !== undefined)
            return _monitorMap[key]
        const comp = monitorComp.createObject(root)
        comp.hyprlandMonitor = hyprlandMonitor
        comp.ready = true
        comp.brightness = _currentBrightness
        _monitorMap[key] = comp
        return comp
    }

    function removeBrightnessMonitor(hyprlandMonitor) {
        const key = hyprlandMonitor.name
        if (_monitorMap[key] !== undefined) {
            _monitorMap[key].destroy()
            delete _monitorMap[key]
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (!event.name.includes("mon"))
                return

            // Rebuild BrightnessMonitor list to match Hyprland monitors
            const newNames = new Set()
            for (let i = 0; i < Hyprland.monitors.length; i++) {
                const m = Hyprland.monitors.get(i)
                newNames.add(m.name)
            }

            // Remove monitors that no longer exist
            for (const key in _monitorMap) {
                if (!newNames.has(key)) {
                    _monitorMap[key].destroy()
                    delete _monitorMap[key]
                }
            }

            // Add/create monitors that are new
            for (let i = 0; i < Hyprland.monitors.length; i++) {
                const m = Hyprland.monitors.get(i)
                if (_monitorMap[m.name] === undefined) {
                    const comp = monitorComp.createObject(root)
                    comp.hyprlandMonitor = m
                    comp.ready = true
                    comp.brightness = _currentBrightness
                    _monitorMap[m.name] = comp
                }
            }
        }
    }

    // ------------------------------------------------------------------------
    // Init: read current brightness from brightnessctl
    // ------------------------------------------------------------------------
    readonly property Process initProc: Process {
        command: ["brightnessctl", "info"]
        stdout: StdioCollector {
            id: initCollector
            onStreamFinished: function() {
                const text = initCollector.text
                const lines = text.split(/\n/)
                let current = -1
                let max = -1
                for (const line of lines) {
                    const m = line.match(/Current brightness:\s+(\d+)/)
                    if (m) current = parseInt(m[1])
                    const mx = line.match(/Max brightness:\s+(\d+)/)
                    if (mx) max = parseInt(mx[1])
                }
                if (isNaN(max) || max === 0 || current < 0) return
                _currentBrightness = current / max
                // Sync all BrightnessMonitor instances
                for (const key in _monitorMap) {
                    _monitorMap[key].brightness = _currentBrightness
                }

            }
        }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                console.warn("[BrightnessService] failed to read brightness, retrying in 5s")
                retryTimer.interval = 5000
                retryTimer.running = true
            }
        }
    }

    Component.onCompleted: initProc.running = true

    // Retry init on failure
    Timer {
        id: retryTimer
        interval: 5000
        running: false
        repeat: true
        onTriggered: initProc.running = true
    }



    // ------------------------------------------------------------------------
    // BrightnessMonitor — tracks brightness for a single Hyprland monitor
    // ------------------------------------------------------------------------
    component BrightnessMonitor: QtObject {
        id: monitor

        required property HyprlandMonitor hyprlandMonitor
        property real brightness: root._currentBrightness
        property bool ready: false

        // Convenience: the name of the Hyprland output (e.g. "eDP-1")
        readonly property string name: hyprlandMonitor.name

        onBrightnessChanged: root.brightnessUpdated()

        function setBrightness(value) {
            root.setBrightness(value)
        }

        // Keep the BrightnessMonitor in sync when the Hyprland monitor is destroyed
    }

    Component {
        id: monitorComp
        BrightnessMonitor {}
    }

    // Shared set command
    Process {
        id: setProc
        running: false
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                console.warn("[BrightnessService] failed to set brightness")
            }
            // Re-read brightness from hardware to update the displayed value
            postSetRead.running = true
        }
    }

    // Read brightness after set to get the real value
    Process {
        id: postSetRead
        command: ["brightnessctl", "info"]
        running: false
        stdout: StdioCollector {
            id: postSetCollector
            onStreamFinished: function() {
                const text = postSetCollector.text
                const lines = text.split(/\n/)
                let current = -1
                let max = -1
                for (const line of lines) {
                    const m = line.match(/Current brightness:\s+(\d+)/)
                    if (m) current = parseInt(m[1])
                    const mx = line.match(/Max brightness:\s+(\d+)/)
                    if (mx) max = parseInt(mx[1])
                }
                if (isNaN(max) || max === 0 || current < 0) return
                _currentBrightness = current / max
            }
        }
    }

    property real _currentBrightness: 0.5

    Component.onDestruction: setProc.running = false
}

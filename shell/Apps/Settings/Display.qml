import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import qs.Universe
import qs.Widgets as Widgets

// Display Settings Panel
// - Monitor selection
// - Display Resolution
// - Display Scale (0.5 <-> 2.0)
// - Variable Refresh Rate (bool, shown only if vrrCapable)

Rectangle {
    id: root
    anchors.fill: parent
    color: Theme.get_color(Theme.colors.surface.darker(3.0))
    radius: Theme.config.settings.cornerRadius

    // ── Parsed monitor data from shell script ──
    property var monitorData: []
    property bool multiMonitor: false
    property bool vrrAvailable: false
    property bool resolutionLocked: false

    property string currentMonitor: "none"
    property string currentResolution: "TEST"
    property real currentScale: 0
    property string currentBitDepth: "8"
    property string currentColorMode: "srgb"
    property string pendingBitDepth: "8"
    property string pendingColorMode: "srgb"

    Process {
        id: monitorInfoProc
        running: true
        command: ["/usr/share/Tethys/helpers/get_monitorInfo.sh"]
        stdout: StdioCollector {
            id: monitorCollector
            onStreamFinished: function() {
                try {
                    root.monitorData = []
                    const list = JSON.parse(monitorCollector.text)
                    for (let i = 0; i < list.length; i++) {
                        root.monitorData.push(list[i])
                    }
                    root.currentMonitor = root.monitorData[0].name
                    root.multiMonitor = list.length > 1
                    root.set_values()
                } catch (e) {
                    console.warn("[Display Settings] Failed to parse monitor info:", e)
                }
            }
        }
    }

    Process {
        id: updateMonitorConf
        running: false
        command: ["/usr/share/Tethys/helpers/displaySettings.sh"]
    }

    // onCurrentMonitorChanged: set_values()

    // ── Layout ──
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Component.onCompleted: {
        //     root._initDropdowns()
        // }

        // ── Monitor selection ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Monitor:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 0

                Widgets.Dropdown {
                    id: monitorList
                    Layout.fillWidth: true
                    enabled: root.multiMonitor
                    currentItem: root.currentMonitor
                    items: get_monitors()
                    onItemSelected: function(index) {
                        root.currentMonitor = root.get_monitors()[index]
                        monitorList.currentItem = root.currentMonitor
                    }
                }
            }
        }

        // ── Resolution ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Resolution:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 0

                Widgets.Dropdown {
                    id: resolutionList
                    Layout.fillWidth: true
                    // enabled: !root.resolutionLocked
                    currentItem: root.currentResolution
                    items: root.get_modes()
                    onItemSelected: function(index) {
                        root.currentResolution = items[index]
                        resolutionList.currentItem = root.currentResolution
                    }
                }
            }
        }

        // ── Scale ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Scale:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }

            Widgets.Dropdown {
                id: scaleList
                Layout.fillWidth: true
                currentItem: String(root.get_scale(root.currentMonitor)) //String(root.currentScale)
                items: [0.5, 0.75, 1.0, 1.25, 1.5, 1.67, 2.0]
                onItemSelected: function(index) {
                    root.currentScale = items[index]
                    scaleList.currentItem = String(items[index])
                }
            }
        }

        // ── VRR ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Variable Refresh Rate:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }

            Widgets.Button {
                enabled: root.vrrAvailable
                text: root.pendingVRR ? "On" : "Off"
                onClicked: root.pendingVRR = !root.pendingVRR
            }
        }

        // ── Bit Depth ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Bit Depth:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }

            Widgets.Button {
                text: root.pendingBitDepth === "10" ? "10-bit" : "8-bit"
                onClicked: root.pendingBitDepth = root.pendingBitDepth === "8" ? "10" : "8"
            }
        }

        // ── Color Mode ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Text {
                text: "Color Mode:"
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
            }

            Widgets.Button {
                text: root.pendingColorMode === "display-p3" ? "HDR" : "sRGB"
                onClicked: root.pendingColorMode = root.pendingColorMode === "srgb" ? "display-p3" : "srgb"
            }
        }
    }




    function get_monitor(name) {
        for (let m = 0; m < root.monitorData.length; m++) {
            if (root.monitorData[m].name === name) {
                return root.monitorData[m]
            } else {
            }
        }
        return null
    }

    function get_monitors() {
        let mons = []
        for (let m = 0; m < root.monitorData.length; m++) {
            mons.push(root.monitorData[m].name)
        }
        return mons
    }

    function get_scale(name) {
        let mon = root.get_monitor(name)
        if (!mon) return "NULL"
        if (!mon.scale) return "None"
        return (mon.scale)
    }

    function get_modes(name) {
        let mon = root.get_monitor(name)
        if (!mon) return ["Undefined"]
        if (!mon.availableModes) return ["None"]
        let modes = []
        for (let i = 0; i < mon.availableModes.length; i++) {
            modes.push(mon.availableModes[i].split(".")[0] + "Hz")
        }
        return modes
    }

    function set_values() {
        var sel = root.get_monitor(root.currentMonitor)
        if (sel) {
            root.vrrAvailable = sel.hardwareDetails.vrrCapable
            root.currentResolution = sel.width + "x" + sel.height + "@" + String(Math.round(sel.refreshRate)) + "Hz"
            root.currentScale = sel.scale
            root.currentBitDepth = sel.currentFormat === "XRGB2101010" ? "10" : "8"
            root.pendingBitDepth = root.currentBitDepth
            root.currentColorMode = sel.colorManagementPreset || "srgb"
            root.pendingColorMode = root.currentColorMode
            // root.pendingVRR = sel.vrr
            resolutionList.items = root.get_modes(root.currentMonitor)
            resolutionList.currentItem = root.currentResolution
            scaleList.currentItem = String(root.currentScale)
        }
        else {
            root.currentResolution = "NULL"
            resolutionList.currentItem = root.currentResolution
        }
    }

    // ── Apply resolution + scale via hl.monitor() Lua API ──
    function applySettings() {
        if (!root.currentMonitor) return

        var monitor = root.currentMonitor
        var mode = root.currentResolution
        var scale = root.currentScale

        // Resolution & Scale via hl.monitor()
        Hyprland.dispatch("hl.monitor({ output = '" + monitor + "', mode = '" + mode + "', position = 'auto', scale = " + scale + " })")

        // VRR toggle (only for capable displays)
        if (root.vrrAvailable) {
            var vrr = root.pendingVRR ? "1" : "0"
            Hyprland.dispatch("hl.vrr({ output = '" + monitor + "', vrr = " + vrr + " })")
        }

        // Bit depth toggle
        if (root.pendingBitDepth !== root.currentBitDepth) {
            Hyprland.dispatch("hl.monitor({ output = '" + monitor + "', mode = '" + mode + "', position = 'auto', scale = " + scale + ", bitdepth = " + root.pendingBitDepth + " })")
        }

        // Color mode toggle
        if (root.pendingColorMode !== root.currentColorMode) {
            Hyprland.dispatch("hl.monitor({ output = '" + monitor + "', mode = '" + mode + "', position = 'auto', scale = " + scale + ", cm = '" + root.pendingColorMode + "' })")
        }

        // Save to monitors.conf
        updateMonitorConf.running = true

        // Re-read monitor state from disk to refresh all values
        monitorInfoProc.running = false
        monitorInfoProc.running = true
    }

    function resetSettings() {
        var mon = root.selectedMonitor
        if (mon) root.pendingVRR = mon.vrr
    }
}

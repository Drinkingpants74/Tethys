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

PanelWindow {
    id: root
    visible: true
    focusable: true
    color: "transparent" // Rectangle is Base

    ListModel {
        id: keybindModel
    }

    property var display: Hyprland.monitorFor(screen)

    function _formatKey(modmask, key, keycode) {
        const parts = []
        if (modmask & 64) parts.push("Super")
        if (modmask & 4)  parts.push("Ctrl")
        if (modmask & 8)  parts.push("Alt")
        if (modmask & 1)  parts.push("Shift")
        if (modmask & 2)  parts.push("Caps")
        if (modmask & 16) parts.push("MOD2")
        if (modmask & 32) parts.push("MOD3")
        if (modmask & 128) parts.push("MOD5")
        const mods = parts.length > 0 ? parts.join(" + ") + " + " : ""
        return (key !== "" ? key : "code:" + keycode) === "" ? mods.slice(0, -3) : mods + (key !== "" ? key : "code:" + keycode)
    }

    implicitWidth: display.width * 0.5
    implicitHeight: display.height * 0.5

    // Get List of Binds:
    // hyprctl binds -j

    Process {
        id: getProc
        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            id: monitorCollector
            onStreamFinished: function() {
                try {
                    const list = Array.isArray(monitorCollector.text) ? monitorCollector.text : JSON.parse(monitorCollector.text)
                    for (let i = 0; i < list.length; i++) {
                        if (list[i].description !== "") {
                            keybindModel.append({
                                "modmask": list[i].modmask,
                                "key": list[i].key,
                                "keycode": list[i].keycode,
                                "description": list[i].description,
                                "dispatcher": list[i].dispatcher,
                                "arg": list[i].arg,
                            })
                        }
                    }
                } catch (e) {
                    console.warn("[Keybinds] Failed to parse bind info:", e)
                }
            }
        }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                console.warn("[Keybinds]: Failed to read Keybinds")
            }
        }
    }

    property var appList: DesktopEntries.applications

    Rectangle {
        id: bkg

        color: Theme.get_color(Theme.colors.surface)// ThemeLogic.add_alpha(Theme.colors.surface, Theme.transparency)
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius
        border.width: 3
        border.color: Theme.get_color(Theme.colors.base)

        ScrollView {
            anchors.fill: parent
            anchors.margins: Theme.config.settings.cornerRadius
            clip: true

            Column {
                width: bkg.width - 20
                spacing: 8
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 10

                Repeater {
                    model: keybindModel

                    Item {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 32

                        Text {
                            anchors.left: parent.left
                            text: _formatKey(modmask, key, keycode)
                            font.pointSize: 18
                            font.bold: true
                            color: Theme.colors.text
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                        }

                        Text {
                            id: arrow
                            anchors.centerIn: parent
                            text: " -> "
                            font.pointSize: 18
                            color: Theme.colors.text
                        }

                        Text {
                            id: desc
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: description || ""
                            font.pointSize: 18
                            color: Theme.colors.text
                        }
                    }
                }

                Item {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 32
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: {
            Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenKeybinds"')
        }
    }
}

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Universe

PopupWindow {
    id: root

    property string panelSide: ""
    property var panelWindow: null
    property Item triggerItem: null

    readonly property var monitor: {
        var window = QsWindow.window
        var screen = window ? window.screen : null
        return screen ? Hyprland.monitorFor(screen) : Hyprland.focusedMonitor
    }

    implicitWidth: 192
    implicitHeight: 84

    color: "transparent"
    grabFocus: true
    visible: false

    readonly property string barPosition: (Theme.config.panel?.position) ?? "bottom"

    // All workspace data from hyprctl (occupied workspaces on this monitor)
    property list<var> workspaceData: []

    // Workspace IDs to display: occupied IDs + one blank at the end
    property var workspaceIds: []

    Component.onCompleted: {
        root.get_edges_and_gravity()
        root.anchor.anchoring.connect(function() {
            if (root.triggerItem && root.panelWindow) {
                root.anchor.rect.width = root.triggerItem.width
                root.anchor.rect.height = root.triggerItem.height

                if (barPosition === "bottom") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y - 8
                } else if (barPosition === "top") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y + 8
                } else if (barPosition === "left") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x + 8
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y
                } else if (barPosition === "right") {
                    root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x - 8
                    root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y
                }
            }
        })
        wsProcess.running = true
    }

    onPanelWindowChanged: {
        if (panelWindow) {
            root.anchor.window = panelWindow
        }
    }

    // Query Hyprland for all workspaces via IPC
    Process {
        id: wsProcess
        command: ["hyprctl", "workspaces", "-j"]

        stdout: StdioCollector {
            id: wsCollector
            onStreamFinished: {
                var raw = []
                try {
                    raw = JSON.parse(wsCollector.text)
                } catch (e) {
                    console.log("[Workspaces] Failed to parse hyprctl workspaces:", e)
                    return
                }
                root.workspaceData = raw
                root.buildWorkspaceIds()
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            var name = event ? String(event.name) : ""
            // Re-query on any event that could change workspace occupancy
            if (name === "workspace" || name === "workspacev2" ||
                name === "createworkspace" || name === "destroyworkspace" ||
                name === "moveworkspace" || name === "openwindow" || name === "closewindow" ||
                name === "movewindow" || name === "movewindowv2" ||
                name === "changeworkspaceid") {
                wsProcess.running = true
            }
        }
    }

    function buildWorkspaceIds() {
        var ids = []

        for (var i = 0; i < root.workspaceData.length; i++) {
            var ws = root.workspaceData[i]
            if (ws.id > 0) {
                ids.push(ws.id)
            }
        }

        // Sort numerically
        ids.sort(function(a, b) { return a - b })

        // Add one blank workspace at the end
        if (ids.length > 0) {
            var maxId = ids[ids.length - 1]
            ids.push(maxId + 1)
        }

        root.workspaceIds = ids
    }

    function get_workspaces() {
        return root.workspaceIds
    }

    function activeWorkspaceId() {
        return monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : -1
    }

    function get_edges_and_gravity() {
        if (barPosition === "bottom") {
            anchor.edges = Edges.Top
            anchor.gravity = Edges.Top
        } else if (barPosition === "top") {
            anchor.edges = Edges.Bottom
            anchor.gravity = Edges.Bottom
        } else if (barPosition === "left") {
            anchor.edges = Edges.Right
            anchor.gravity = Edges.Right
        } else if (barPosition === "right") {
            anchor.edges = Edges.Left
            anchor.gravity = Edges.Left
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.get_color(Theme.colors.surface)
        border.width: 3
        border.color: Theme.get_color(Theme.colors.base)
        radius: Theme.config.settings.cornerRadius

        Grid {
            anchors.centerIn: parent
            columns: 5
            spacing: 12

            Repeater {
                model: root.workspaceIds

                delegate: Item {
                    required property int modelData

                    width: 24
                    height: 24

                    property int workspaceId: modelData
                    property var wsData: root.workspaceData.find(function(w) { return w.id === workspaceId })
                    property bool isBlank: workspaceId === (root.workspaceIds[root.workspaceIds.length - 1])
                    property bool isActive: workspaceId === root.activeWorkspaceId()

                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: isActive ? Theme.colors.surface : Theme.colors.accent
                    }

                    Text {
                        anchors.centerIn: parent
                        text: isBlank ? "+" : String(workspaceId)
                        color: isActive ? Theme.colors.base : Theme.colors.text
                        font.pixelSize: 18
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            Hyprland.dispatch("hl.dsp.focus({ workspace = '" + workspaceId + "'})")
                            root.visible = false
                        }
                    }
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.visible = false
    }
}

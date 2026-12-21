import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import qs.Universe
import qs.Widgets as Widgets

PanelWindow {
    id: root
    visible: false
    focusable: true
    color: "transparent" // Rectangle is Base

    property var display: Hyprland.monitorFor(screen)

    implicitWidth: display.width * 0.5
    implicitHeight: display.height * 0.5


    property var appList: DesktopEntries.applications

    Rectangle {
        id: bkg

        color: Theme.get_color(Theme.colors.surface)// ThemeLogic.add_alpha(Theme.colors.surface, Theme.transparency)
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius
        border.width: 3
        border.color: Theme.get_color(Theme.colors.base)
    }

    SearchField {
        id: searchField

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 12
        }

        height: 36
        placeholderText: "Search Applications..."
        font.pixelSize: 14
        background: Rectangle {
            color: Theme.colors.base.darker(2)
            border.width: 1
            border.color: Theme.colors.surface
            radius: 6
        }
        onTextChanged: root.filterApps(text)
        onAccepted: {
            if (resultsList.count > 0 && resultsList.currentIndex >= 0) {
                const entry = resultsModel.get(resultsList.currentIndex)
                if (entry && entry.id && entry.exec) {
                    root.appLaunchRequested({
                        id: entry.id,
                        name: entry.name,
                        icon: entry.icon,
                        exec: entry.exec
                    })
                }
            }
        }
    }

    // Filtered results
    ListModel { id: resultsModel }

    ListView {
        id: resultsList
        anchors {
            top: searchField.bottom
            topMargin: 8
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 12
        }
        clip: true
        model: resultsModel
        currentIndex: 0
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 40
        preferredHighlightEnd: parent.height - 40
        highlight: Rectangle {
            radius: 6
            color: Theme.colors.accent.darker(1.5)
            opacity: 0.3
        }

        delegate: Item {
            id: app
            required property int index
            required property string id
            required property string name
            required property string icon
            required property string exec

            width: resultsList.width
            height: 44

            Rectangle {
                id: rect
                anchors.fill: parent
                radius: 6
                color: mouse.containsMouse
                // resultsList.currentIndex === app.index
                    ? Theme.get_color(Theme.colors.accent.lighter(1.5))
                    : "transparent"
            }

            Row {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                    margins: 12
                }
                spacing: 12

                Image {
                    id: icon
                    width: 32
                    height: 32
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                    source: Quickshell.iconPath(app.icon, "image-missing")
                    sourceSize.width: 32
                    sourceSize.height: 32
                }

                Text {
                    id: label
                    anchors.verticalCenter: parent.verticalCenter
                    text: app.name
                    color: Theme.colors.text
                    font.bold: mouse.containsMouse
                    // resultsList.currentIndex === app.index
                        ? true : false
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    root.appLaunchRequested({
                        id: app.id,
                        name: app.name,
                        icon: app.icon,
                        exec: app.exec
                    })
                }
                onHoveredChanged: {
                    rect.color = mouse.containsMouse
                        ? Theme.get_color(Theme.colors.accent.lighter(1.5))
                        : "transparent"
                    label.font.bold = mouse.containsMouse
                        ? true : false
                }
            }
        }
    }


    // Search text
    property string searchQuery: ""
    property var selectedEntry: null

    /** Emitted when user wants to launch an app */
    signal appLaunchRequested(var entry)

    // === Filtering ===

    function filterApps(query) {
        resultsModel.clear()

        var temp = appList.values || []

        var apps = []

        for (let i = 0; i < temp.length; i++) {
            apps.push(temp[i])
        }

        apps.sort()

        if (!query || query.length < 1) {
            // Show all apps (limited)
            // for (let i = 0; i < Math.min(apps.length, 20); i++) {
            for (let i = 0; i < apps.length; i++) {
                let entry = apps[i]
                if (entry && entry.id && !entry.noDisplay && entry.name) {
                    resultsModel.append({
                        "id": entry.id,
                        "name": entry.name,
                        "icon": entry.icon || "",
                        "exec": entry.execString || ""
                    })
                }
            }
            return
        }

        // Case-insensitive search
        var q = query.toLowerCase()
        for (let i = 0; i < apps.length; i++) {
            let entry = apps[i]
            if (!entry || !entry.id || entry.noDisplay || !entry.name) continue

            let nameLower = entry.name.toLowerCase()
            let idLower = entry.id.toLowerCase()

            if (nameLower.includes(q) || idLower.includes(q)) {
                resultsModel.append({
                    "id": entry.id,
                    "name": entry.name,
                    "icon": entry.icon || "",
                    "exec": entry.execString || ""
                })
            }
        }
    }


    // === Show / Hide ===

    function show() {
        visible = true
        searchField.forceActiveFocus()
        searchField.text = ""
        filterApps("")
    }

    function hide() {
        visible = false
        // enabled = false
        searchField.text = ""
        filterApps("")
    }

    function toggle() {
        visible ? hide() : show()
    }

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() {
            // Re-filter if the panel is open and visible
            if (root.visible) {
                root.filterApps(searchField.text)
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.hide()
    }

    Shortcut {
        sequence: "Enter"
        onActivated: {
            if (resultsList.count > 0 && resultsList.currentIndex >= 0) {
                const entry = resultsModel.get(resultsList.currentIndex)
                if (entry && entry.id && entry.exec) {
                    root.appLaunchRequested({
                        id: entry.id,
                        name: entry.name,
                        icon: entry.icon,
                        exec: entry.exec
                    })
                }
            }
            root.hide()
        }
    }


}

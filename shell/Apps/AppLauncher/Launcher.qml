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
    visible: true
    focusable: true
    color: "transparent" // Rectangle is Base

    // Used to hide Test and Service Apps
    readonly property var hiddenIDs: [
        "qv4l2", "qvidcap", "qt5ct", "qt6ct",
        "uuctl", "footclient", "foot-server"
    ]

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

        // focus: true
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 12
        }

        height: 36
        placeholderText: "Search applications by name, category, or keyword..."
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

    // Available categories across all apps (for tag filter display)
    property var availableTags: []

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
        snapMode: ListView.SnapToItem
        boundsBehavior: Flickable.StopAtBounds

        delegate: Item {
            id: app
            required property int index
            required property string id
            required property string name
            required property string icon
            required property string exec
            required property string subtitle

            width: resultsList.width
            height: 44

            Rectangle {
                id: rect
                anchors.fill: parent
                radius: 6
                color: resultsList.currentIndex === app.index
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

                Column {
                    // anchors.verticalCenter: parent.verticalCenter
                    // anchors.left: icon.right
                    // anchors.leftMargin: 12
                    // spacing: 2

                    Text {
                        id: nameText
                        anchors.left: parent.left
                        text: app.name
                        color: Theme.colors.text
                        font.pixelSize: 14
                        elide: Text.ElideRight
                    }

                    Text {
                        anchors.left: parent.left
                        text: app.subtitle || ""
                        color: Theme.colors.text.darker(1.5)
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        visible: app.subtitle !== ""
                    }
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
                    if (mouse.containsMouse) {
                        resultsList.currentIndex = app.index
                    }
                }
            }
        }
    }

    Timer {
        id: focusTimer
        interval: 50
        repeat: false
        onTriggered: {
            if (root.visible) {
                searchField.forceActiveFocus()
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

        var temp = DesktopEntries.applications.values || []

        var apps = []

        for (let i = 0; i < temp.length; i++) {
            let entry = temp[i]
            if (!entry || !entry.id || entry.noDisplay || !entry.name) { continue }
            if (hiddenIDs.indexOf(entry.id) !== -1) { continue }
            console.log(entry.name + " | " + entry.id)
            apps.push(temp[i])
        }

        apps.sort((a, b) => (a.name || "").localeCompare(b.name || "", undefined, { sensitivity: "base" }))

        // Collect available tags/categories for display
        var tagSet = []
        for (let i = 0; i < apps.length; i++) {
            let entry = apps[i]
            if (!entry || !entry.id || entry.noDisplay || !entry.name) continue
            if (entry.categories) {
                for (let j = 0; j < entry.categories.length; j++) {
                    if (tagSet.indexOf(entry.categories[j]) === -1) {
                        tagSet.push(entry.categories[j])
                    }
                }
            }
        }
        availableTags = tagSet.slice(0, 30) // Cap at reasonable number

        if (!query || query.length < 1) {
            // Show all apps
            for (let i = 0; i < apps.length; i++) {
                let entry = apps[i]
                if (entry && entry.id && !entry.noDisplay && entry.name) {
                    resultsModel.append({
                        "id": entry.id,
                        "name": entry.name,
                        "icon": entry.icon || "",
                        "exec": entry.execString || "",
                        "subtitle": buildSubtitle(entry),
                        "categories": entry.categories || [],
                        "keywords": entry.keywords || []
                    })
                }
            }
            return
        }

        // Case-insensitive multi-field search
        var q = query.toLowerCase()
        for (let i = 0; i < apps.length; i++) {
            let entry = apps[i]
            if (!entry || !entry.id || entry.noDisplay || !entry.name) continue

            let nameLower = entry.name.toLowerCase()
            let idLower = entry.id.toLowerCase()
            let genericLower = entry.genericName ? entry.genericName.toLowerCase() : ""
            let commentLower = entry.comment ? entry.comment.toLowerCase() : ""

            let matches = false

            // Name and id always searchable
            if (nameLower.includes(q) || idLower.includes(q)) {
                matches = true
            }

            // Generic name (e.g., "Web Browser")
            if (!matches && genericLower.includes(q)) {
                matches = true
            }

            // Comment / description
            if (!matches && commentLower.includes(q)) {
                matches = true
            }

            // Categories (e.g., "Audio", "Video", "Graphics")
            if (!matches && entry.categories) {
                for (let j = 0; j < entry.categories.length; j++) {
                    if (entry.categories[j].toLowerCase().includes(q)) {
                        matches = true
                        break
                    }
                }
            }

            // Keywords (desktop entry keywords)
            if (!matches && entry.keywords) {
                for (let j = 0; j < entry.keywords.length; j++) {
                    if (entry.keywords[j].toLowerCase().includes(q)) {
                        matches = true
                        break
                    }
                }
            }

            if (matches) {
                resultsModel.append({
                    "id": entry.id,
                    "name": entry.name,
                    "icon": entry.icon || "",
                    "exec": entry.execString || "",
                    "subtitle": buildSubtitle(entry),
                    "categories": entry.categories || [],
                    "keywords": entry.keywords || []
                })
            }
        }
    }

    /** Build a human-readable subtitle from an entry's categories and keywords */
    function buildSubtitle(entry) {
        var parts = []
        if (entry.genericName && entry.genericName.length > 0) {
            parts.push(entry.genericName)
        }
        if (entry.categories && entry.categories.length > 0) {
            // Show first few category labels, stripped to display form
            var maxCats = 3
            var count = Math.min(entry.categories.length, maxCats)
            for (var i = 0; i < count; i++) {
                parts.push(cleanupCategory(entry.categories[i]))
            }
            if (entry.categories.length > maxCats) {
                parts.push("...")
            }
        }
        return parts.join("  ")
    }

    /** Strip a category string to a readable label.
     *  e.g. "audiovideo" -> "Audio", "graphics" -> "Graphics", "com.steam.Steam" -> "Steam" */
    function cleanupCategory(cat) {
        if (!cat) return ""
        // Remove trailing "-entry" (desktop file suffix)
        var clean = cat.replace(/-entry$/, "")
        // Split on known separators and take the last meaningful segment
        var segments = clean.split(/[;\s_-]+/)
        if (segments.length > 0) {
            var last = segments[segments.length - 1]
            // Capitalize
            return last.charAt(0).toUpperCase() + last.slice(1)
        }
        return clean
    }


    // === Show / Hide ===

    function show() {
        visible = true
        searchField.text = ""
        filterApps("")
        focusTimer.restart()
        // Pre-populate tag suggestions in the placeholder
        // if (availableTags.length > 0) {
        //     // Show a few example tags as hints
        //     var examples = availableTags.slice(0, 5)
        //     var hint = examples.map(cleanupCategory).join(", ")
        //     searchField.placeholderText = "Search applications by name, category, or keyword... (" + hint + ")"
        // }
    }

    function hide() {
        // visible = false
        // enabled = false
        // searchField.text = ""
        // filterApps("")
        Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenLauncher"')
    }

    function toggle() {
        visible ? hide() : show()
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

    Shortcut {
        sequence: "Up"
        onActivated: {
            if (resultsList.count > 0) {
                resultsList.currentIndex = Math.max(0, resultsList.currentIndex - 1)
            }
        }
    }

    Shortcut {
        sequence: "Down"
        onActivated: {
            if (resultsList.count > 0) {
                resultsList.currentIndex = Math.min(resultsList.count - 1, resultsList.currentIndex + 1)
            }
        }
    }


}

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
    color: "transparent"

    property var display: Hyprland.monitorFor(screen)

    implicitWidth: 480
    implicitHeight: 520

    // Number of columns for the emoji grid
    property int columns: 8

    ListModel {
        id: resultsModel
    }

    property var emojiList: []

    Rectangle {
        id: bkg
        color: Theme.get_color(Theme.colors.surface)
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
        placeholderText: "Search emojis..."
        font.pixelSize: 14
        background: Rectangle {
            color: Theme.colors.base.darker(2)
            border.width: 1
            border.color: Theme.colors.surface
            radius: 6
        }
        onTextChanged: root.filterEmojis(text)
        onAccepted: {
            if (resultsModel.count > 0 && resultsList.currentIndex >= 0) {
                const emojiItem = resultsModel.get(resultsList.currentIndex)
                if (emojiItem) {
                    root.copyEmoji(emojiItem.emoji)
                }
            }
        }
    }

    // Emoji grid
    GridView {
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
        cellWidth: (parent.width - 24) / root.columns
        cellHeight: cellWidth
        highlightRangeMode: GridView.NoHighlightRange
        highlight: Rectangle {
            radius: 6
            color: Theme.colors.accent.darker(1.5)
            opacity: 0.3
        }

        delegate: Item {
            id: emojiItem
            required property int index
            required property string emoji
            required property string keywords

            width: resultsList.cellWidth
            height: resultsList.cellHeight

            Rectangle {
                anchors.fill: parent
                radius: 6
                color: mouseArea.containsMouse
                    ? Theme.get_color(Theme.colors.accent.lighter(1.5))
                    : "transparent"
            }

            Text {
                anchors.centerIn: parent
                text: emojiItem.emoji
                font.pixelSize: Math.max(12, Math.floor(resultsList.cellWidth * 0.55))
                color: Theme.colors.text
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    resultsList.currentIndex = emojiItem.index
                    root.copyEmoji(emojiItem.emoji)
                }
                onPositionChanged: {
                    resultsList.currentIndex = emojiItem.index
                }
            }
        }
    }

    // Status text at bottom
    Text {
        anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            leftMargin: 12
            rightMargin: 12
            bottomMargin: 8
        }
        text: resultsModel.count + " emoji" + (resultsModel.count !== 1 ? "s" : "")
        color: Theme.colors.text.darker(2)
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
    }

    // Load emojis from JSON file
    Process {
        id: loadEmojis
        running: true
        command: ["cat", "/usr/share/Tethys/shell/Apps/Emoji/emojis.json"]
        stdout: StdioCollector {
            id: emojiCollector
            onStreamFinished: function() {
                try {
                    const raw = JSON.parse(emojiCollector.text)
                    if (Array.isArray(raw)) {
                        emojiList = raw
                    }
                } catch (e) {
                    console.warn("[Emoji] Failed to parse emojis.json:", e)
                }
                root.filterEmojis("")
            }
        }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                console.warn("[Emoji] Failed to load emojis.json")
            }
        }
    }

    // Clipboard process (wl-copy)
    Process {
        id: clipboardProc
        running: false
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                console.warn("[Emoji] Failed to copy to clipboard")
            } else {
                Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenEmojis"')
            }
        }
    }

    /** Copy an emoji to the clipboard */
    function copyEmoji(emoji) {
        clipboardProc.command = ["wl-copy", emoji]
        clipboardProc.running = true
    }

    // Filtering
    function filterEmojis(query) {
        console.log("FILTERING")
        resultsModel.clear()

        var needle = query.trim().toLowerCase()

        // If we haven't loaded yet, skip
        if (emojiList.length === 0) return

        var count = 0
        var maxResults = 200

        for (var i = 0; i < emojiList.length; i++) {
            var item = emojiList[i]
            if (!item || !item.e) continue

            if (!needle) {
                resultsModel.append({
                    "emoji": item.e,
                    "keywords": item.k || ""
                })
                count++
                if (count >= maxResults) break
            } else {
                if (item.k && item.k.toLowerCase().indexOf(needle) >= 0) {
                    resultsModel.append({
                        "emoji": item.e,
                        "keywords": item.k || ""
                    })
                    count++
                }
            }
        }
    }

    // Show/Hide
    function show() {
        visible = true
        searchField.forceActiveFocus()
        searchField.text = ""
        filterEmojis("")
    }

    function hide() {
        visible = false
        searchField.text = ""
        filterEmojis("")
    }

    function toggle() {
        visible ? hide() : show()
    }

    // Keyboard shortcuts
    Shortcut {
        sequence: "Escape"
        onActivated: Hyprland.dispatch('hl.dsp.global "TETHYS_SHELL:OpenEmojis"')
    }

    Shortcut {
        sequence: "Enter"
        onActivated: {
            if (resultsModel.count > 0 && resultsList.currentIndex >= 0) {
                const emojiItem = resultsModel.get(resultsList.currentIndex)
                if (emojiItem) {
                    root.copyEmoji(emojiItem.emoji)
                }
            }
            root.hide()
        }
    }

    Shortcut {
        sequence: "Tab"
        onActivated: {
            if (resultsModel.count > 0) {
                resultsList.currentIndex = (resultsList.currentIndex + 1) % resultsModel.count
            }
        }
    }

    Shortcut {
        sequence: "Shift+Tab"
        onActivated: {
            if (resultsModel.count > 0) {
                resultsList.currentIndex = (resultsList.currentIndex - 1 + resultsModel.count) % resultsModel.count
            }
        }
    }
}

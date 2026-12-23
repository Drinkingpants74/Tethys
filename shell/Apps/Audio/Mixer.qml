pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Pipewire

import qs.Universe
import qs.Widgets
import "../Audio/AudioService.qml"
import "../Audio" as AudioModule

PopupWindow {
    id: root

    property string panelSide: ""
    property var panelWindow: null
    property Item triggerItem: null

    readonly property string barPosition: (Theme.config.panel?.position) ?? "bottom"

    onPanelWindowChanged: {
        if (panelWindow) {
            root.anchor.window = panelWindow
        }
    }

    property real localOutputVolume: 0
    property int lastSinkId: -1
    property real localInputVolume: 0
    property int lastSourceId: -1

    color: "transparent"
    visible: false
    grabFocus: true

    // Object trackers to bind audio properties
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSource]
    }

    readonly property bool outputAvailable: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio
    readonly property bool inputAvailable: Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio

    // ── Sync local volume when default device changes ──
    Connections {
        target: Pipewire
        function onDefaultAudioSinkChanged() {
            if (Pipewire.defaultAudioSink) {
                lastSinkId = Pipewire.defaultAudioSink.id
                localOutputVolume = Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio.volume : 0
            } else {
                lastSinkId = -1
                localOutputVolume = 0
            }
        }
    }

    Connections {
        target: Pipewire
        function onDefaultAudioSourceChanged() {
            if (Pipewire.defaultAudioSource) {
                lastSourceId = Pipewire.defaultAudioSource.id
                localInputVolume = Pipewire.defaultAudioSource.audio ? Pipewire.defaultAudioSource.audio.volume : 0
            } else {
                lastSourceId = -1
                localInputVolume = 0
            }
        }
    }

    // ── Sync local input volume from external changes ──
    Timer {
        id: syncTimer
        interval: 100
        running: true
        repeat: true
        onTriggered: {
            if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio
                && Pipewire.defaultAudioSource.audio.id === lastSourceId) {
                var diff = localInputVolume - Pipewire.defaultAudioSource.audio.volume
                if (Math.abs(diff) >= 0.01)
                    localInputVolume = Pipewire.defaultAudioSource.audio.volume
            }
        }
    }

    // ── Device selector models ──
    ListModel { id: sinkModel }
    ListModel { id: sourceModel }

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

        _refreshSinks()
        _refreshSources()
    }

    function _refreshSinks() {
        sinkModel.clear()
        for (var i = 0; i < Pipewire.nodes.length; i++) {
            var node = Pipewire.nodes.get(i)
            if (node && node.isSink && node.audio) {
                sinkModel.append({"index": i, "description": node.description, "id": node.id})
            }
        }
    }

    function _refreshSources() {
        sourceModel.clear()
        for (var i = 0; i < Pipewire.nodes.length; i++) {
            var node = Pipewire.nodes.get(i)
            if (node && !node.isSink && node.audio) {
                sourceModel.append({"index": i, "description": node.description, "id": node.id})
            }
        }
    }

    // Refresh when new nodes appear
    Connections {
        target: Pipewire
        function onNodesChanged() {
            _refreshSinks()
            _refreshSources()
        }
    }

    implicitWidth: outputAvailable ? inputAvailable ? 360 : 360 : 320
    implicitHeight: outputAvailable ? inputAvailable ? 460 : 380 : 280

    // ── Background with close-on-outside-click ──
    Rectangle {
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius
        color: Theme.get_color(Theme.colors.surface)
        border.width: 2
        border.color: Theme.get_color(Theme.colors.base)

        MouseArea {
            anchors.fill: parent
            enabled: root.visible
        }
    }

    ColumnLayout {
        id: contentLayout
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 16
        spacing: 18

        // ═══════════════════════════════════════════
        // OUTPUT VOLUME
        // ═══════════════════════════════════════════
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10
            enabled: outputAvailable
            opacity: outputAvailable ? 1.0 : 0.45

            // Mute button + device name row
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Controls.Button {
                    id: outputMuteBtn
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    Layout.alignment: Qt.AlignVCenter
                    flat: true
                    contentItem: Text {
                        anchors.centerIn: parent
                        text: outputMuteBtn._outputMuteIcon
                        font.pixelSize: 20
                        color: Theme.colors.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: Theme.config.settings.cornerRadius
                        color: {
                            if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio
                                && Pipewire.defaultAudioSink.audio.muted)
                                return Qt.darker(Theme.colors.red, 1.3)
                            return Theme.get_color(Theme.colors.surface)
                        }
                        border.width: 1
                        border.color: Theme.colors.accent
                    }

                    property string _outputMuteIcon: {
                        if (!Pipewire.defaultAudioSink || !Pipewire.defaultAudioSink.audio) return "🔊"
                        return Pipewire.defaultAudioSink.audio.muted ? "🔇" : "🔊"
                    }

                    onClicked: {
                        AudioModule.AudioService.audio_muted()
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Output Device"
                        font.bold: true
                        font.pixelSize: 14
                        font.family: Theme.textFont
                        color: Theme.colors.text
                    }

                    Text {
                        Layout.fillWidth: true
                        text: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.description : "No output device"
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        font.family: Theme.textFont
                        color: Qt.lighter(Theme.colors.text, 1.3)
                    }
                }
            }

            // Device selector
            Dropdown {
                id: sinkSelector
                Layout.fillWidth: true
                items: sinkModel
                currentItem: _sinkCurrent()
                itemHeight: 28

                function _sinkCurrent() {
                    if (Pipewire.defaultAudioSink)
                        return Pipewire.defaultAudioSink.description
                    if (sinkModel.count > 0)
                        return sinkModel.get(0).description
                    return "No output device"
                }

                onItemSelected: function(idx) {
                    var item = sinkModel.get(idx)
                    if (item) {
                        var node = Pipewire.nodes.get(item.index)
                        if (node && node.isSink)
                            Pipewire.preferredDefaultAudioSink = node
                    }
                }
            }

            // Volume slider
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "🔈"
                        font.pixelSize: 14
                    }

                    Text {
                        text: "🔊"
                        font.pixelSize: 14
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: Math.round(outputVolumeSlider.value * 100) + "%"
                        font.pixelSize: 13
                        font.bold: true
                        font.family: Theme.textFont
                        color: Theme.colors.text
                    }
                }

                Controls.Slider {
                    id: outputVolumeSlider
                    Layout.fillWidth: true
                    from: 0.0
                    to: 1.5
                    value: localOutputVolume
                    stepSize: 0.01

                    onValueChanged: {
                        localOutputVolume = value
                        if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) {
                            AudioModule.AudioService.audio_set(value)
                        }
                    }

                    onPressedChanged: {
                        if (pressed) {
                            localOutputVolume = value
                        }
                    }

                    handle: Rectangle {
                        x: outputVolumeSlider.leftPadding + outputVolumeSlider.visualPosition * (outputVolumeSlider.availableWidth - width)
                        y: outputVolumeSlider.topPadding + (outputVolumeSlider.availableHeight - height) / 2
                        width: 18
                        height: 18
                        radius: 9
                        color: Theme.colors.text
                        border.width: 2
                        border.color: Theme.colors.base
                    }
                }
            }
        }

        // Separator
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.colors.border
        }

        // ═══════════════════════════════════════════
        // INPUT VOLUME
        // ═══════════════════════════════════════════
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10
            enabled: inputAvailable
            opacity: inputAvailable ? 1.0 : 0.45

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Controls.Button {
                    id: inputMuteBtn
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    Layout.alignment: Qt.AlignVCenter
                    flat: true
                    contentItem: Text {
                        anchors.centerIn: parent
                        text: inputMuteBtn._inputMuteIcon
                        font.pixelSize: 20
                        color: Theme.colors.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: Theme.config.settings.cornerRadius
                        color: {
                            if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio
                                && Pipewire.defaultAudioSource.audio.muted)
                                return Qt.darker(Theme.colors.red, 1.3)
                            return Theme.get_color(Theme.colors.surface)
                        }
                        border.width: 1
                        border.color: Theme.colors.accent
                    }

                    property string _inputMuteIcon: {
                        if (!Pipewire.defaultAudioSource || !Pipewire.defaultAudioSource.audio) return "🎤"
                        return Pipewire.defaultAudioSource.audio.muted ? "🔇" : "🎤"
                    }

                    onClicked: {
                        if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio) {
                            Pipewire.defaultAudioSource.audio.muted = !Pipewire.defaultAudioSource.audio.muted
                            Pipewire.defaultAudioSource.audio.volume = localInputVolume
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Input Device"
                        font.bold: true
                        font.pixelSize: 14
                        font.family: Theme.textFont
                        color: Theme.colors.text
                    }

                    Text {
                        Layout.fillWidth: true
                        text: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.description : "No input device"
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        font.family: Theme.textFont
                        color: Qt.lighter(Theme.colors.text, 1.3)
                    }
                }
            }

            // Device selector
            Dropdown {
                id: sourceSelector
                Layout.fillWidth: true
                items: sourceModel
                currentItem: _sourceCurrent()
                itemHeight: 28

                function _sourceCurrent() {
                    if (Pipewire.defaultAudioSource)
                        return Pipewire.defaultAudioSource.description
                    if (sourceModel.count > 0)
                        return sourceModel.get(0).description
                    return "No input device"
                }

                onItemSelected: function(idx) {
                    var item = sourceModel.get(idx)
                    if (item) {
                        var node = Pipewire.nodes.get(item.index)
                        if (node && !node.isSink)
                            Pipewire.preferredDefaultAudioSource = node
                    }
                }
            }

            // Volume slider
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "🔈"
                        font.pixelSize: 14
                    }

                    Text {
                        text: "🎤"
                        font.pixelSize: 14
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: Math.round(inputVolumeSlider.value * 100) + "%"
                        font.pixelSize: 13
                        font.bold: true
                        font.family: Theme.textFont
                        color: Theme.colors.text
                    }
                }

                Controls.Slider {
                    id: inputVolumeSlider
                    Layout.fillWidth: true
                    from: 0.0
                    to: 1.5
                    value: localInputVolume
                    stepSize: 0.01

                    onValueChanged: {
                        localInputVolume = value
                        if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio) {
                            Pipewire.defaultAudioSource.audio.volume = value
                            Pipewire.defaultAudioSource.audio.muted = (value > 0)
                        }
                    }

                    handle: Rectangle {
                        x: inputVolumeSlider.leftPadding + inputVolumeSlider.visualPosition * (inputVolumeSlider.availableWidth - width)
                        y: inputVolumeSlider.topPadding + (inputVolumeSlider.availableHeight - height) / 2
                        width: 18
                        height: 18
                        radius: 9
                        color: Theme.colors.text
                        border.width: 2
                        border.color: Theme.colors.base
                    }
                }
            }
        }

        // Bottom spacer
        Item { Layout.fillHeight: true }
    }

    function get_edges_and_gravity() {
        if (root.barPosition === "bottom") {
            root.anchor.edges = Edges.Top
            root.anchor.gravity = Edges.Top
        } else if (root.barPosition === "top") {
            root.anchor.edges = Edges.Bottom
            root.anchor.gravity = Edges.Bottom
        } else if (root.barPosition === "left") {
            root.anchor.edges = Edges.Right
            root.anchor.gravity = Edges.Right
        } else if (root.barPosition === "right") {
            root.anchor.edges = Edges.Left
            root.anchor.gravity = Edges.Left
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.visible = false
    }
}

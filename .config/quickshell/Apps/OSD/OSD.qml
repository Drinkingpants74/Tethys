import QtQuick
import QtQuick.Controls
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import qs.Universe
import qs.Widgets as Widgets
import "../Audio" as Audio
import "BrightnessService.qml"

PanelWindow {
    id: root
    visible: false
    focusable: false
    color: "transparent"
    exclusiveZone: 0

    property var display: Hyprland.monitorFor(screen)

    // anchors.bottom: true
    // margins.bottom: 80

    anchors.top: true
    margins.top: 80

    implicitWidth: 400
    implicitHeight: 60

    Connections {
        target: BrightnessService
        function onBrightnessUpdated() {
            root.show()
            brightnessLabel.visible = true
            volumeLabel.visible = false
        }
    }

    Connections {
        target: Audio.AudioService
        function onAudioUpdated() {
            root.show()
            brightnessLabel.visible = false
            volumeLabel.visible = true
        }
    }

    // Click-through mask so the OSD doesn't block mouse events
    mask: Region {}

    Rectangle {
        id: bkg

        color: Theme.get_color(Theme.colors.base)
        anchors.fill: parent
        radius: Theme.config.settings.cornerRadius
        border.width: 3
        border.color: Theme.get_color(Theme.colors.accent)
    }

    Text {
        id: brightnessLabel
        anchors.centerIn: parent
        text: "Brightness: " + String(Math.round(BrightnessService.brightness * 100)) + "%"
        color: Theme.colors.text
    }

    Text {
        id: volumeLabel
        anchors.centerIn: parent
        text: "Volume: " + String(Math.round(Audio.AudioService.deviceVolume * 100)) + "%"
        color: Theme.colors.text
    }


    Timer {
        id: hideTimer
        interval: 1000
        running: false
        repeat: false
        onTriggered: root.visible = false
    }

    function show() {
        visible = true
        hideTimer.running = false
        hideTimer.running = true
    }

    function hide() {
        visible = false
        hideTimer.running = false
    }

    function toggle() {
        visible ? hide() : show()
    }

}

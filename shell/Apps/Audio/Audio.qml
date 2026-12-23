import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Pipewire
import qs.Universe

Text {
    id: root

    Connections {
        target: AudioService
        function onAudioUpdated() {
            root.text = root.get_audio_icon()
        }
    }

    signal clicked()
    signal right_clicked()

    visible: true

    font.pixelSize: Math.round(Theme.config.panel.height * 0.85)
    font.family: Theme.iconFont.name

    text: get_audio_icon()
    color: Theme.colors.text

    MouseArea {
        anchors.fill: parent
        onClicked: {
            parent.parent.popupRequested(root)
        }
        cursorShape: Qt.PointingHandCursor
    }

    function get_audio_icon() {
        if (Pipewire.defaultAudioSink == null) {
            // Volume Disabled
            return "\ue04f"
        }
        if (Pipewire.defaultAudioSink.audio.muted) {
            // Mute
            return "\ue710"
        }
        if (Pipewire.defaultAudioSink.audio.volume <= 0.0) {
            // Mute
            return "\ue710"
        } else if (Pipewire.defaultAudioSink.audio.volume <= 0.15) {
            // Volume Low
            return "\ue04e"
        } else if (Pipewire.defaultAudioSink.audio.volume <= 0.65) {
            // Volume Mid
            return "\ue04d"
        } else {
            // Volume High
            return "\ue050"
        }
    }

}

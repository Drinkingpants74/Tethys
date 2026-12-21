pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Pipewire

Singleton {
    id: root

    property real deviceVolume: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio.volume : 0

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSource]
    }

    signal audioUpdated()

    function doUpdate() {
        deviceVolume = Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio.volume : 0
        audioUpdated()
    }


    function audio_increase() {
        if (!Pipewire.defaultAudioSink) return
        Pipewire.defaultAudioSink.audio.volume += 0.05
        if (Pipewire.defaultAudioSink.audio.volume > 1.0) {
            Pipewire.defaultAudioSink.audio.volume = 1.0
        }
        Pipewire.defaultAudioSink.audio.muted = false
        doUpdate()
    }

    function audio_decrease() {
        if (!Pipewire.defaultAudioSink) return
        Pipewire.defaultAudioSink.audio.volume -= 0.05
        if (Pipewire.defaultAudioSink.audio.volume < 0.0) {
            audio_muted()
        }
        doUpdate()
    }

    function audio_muted() {
        if (!Pipewire.defaultAudioSink) return
        Pipewire.defaultAudioSink.audio.volume = 0.0
        Pipewire.defaultAudioSink.audio.muted = true
        doUpdate()
    }

    function audio_set(value) {
        if (!Pipewire.defaultAudioSink) return
        Pipewire.defaultAudioSink.audio.volume = value
        Pipewire.defaultAudioSink.audio.muted = (value <= 0.0)
        doUpdate()
    }
}

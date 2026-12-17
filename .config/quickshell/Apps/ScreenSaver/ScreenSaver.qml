import Quickshell.Wayland
import Quickshell.Wayland._BackgroundEffect
import Quickshell.Io
import qs.Universe
import QtQuick

// ============================================================================
// ScreenSaver — a full-screen image with a sine-wave color tint animation
// ============================================================================
//
// Usage (in shell.qml):
//
//   import qs.Services
//
//   ScreenSaver {
//       source: "file:///home/steve/Pictures/wallpaper.png"
//       image: null  // or a pre-loaded Image/Rectangle component
//
//       tintMode: ScreenSaver.Mix    // Mix | Multiply | Colorize | Hue
//       tintColor: Theme.accent
//
//       speed: 0.3                    // animation speed (seconds per cycle)
//       amplitude: 0.4                // color shift intensity (0–1)
//       brightness: 0.1               // brightness oscillation (-1 to 1)
//
//       onStarted: function() { console.log("Screen saver started") }
//       onFinished: function() { console.log("Screen saver finished") }
//   }
// ============================================================================

Item {
    id: root

    // === Customizable Properties ===

    /** Image source file path (e.g. "file:///path/to/wallpaper.png") */
    property url source: ""

    /** Tint color mixed into the image (default: theme accent) */
    property color tintColor: Theme.colors.accent

    /** How the tint color is mixed with the image */
    /** Mix = standard blend, Multiply = darker, Colorize = hue shift, Hue = hue-only */
    property int tintMode: ScreenSaver.Mix

    /** Animation cycle length in seconds (default 8) */
    property real speed: 8.0

    /** How far the tint color shifts from neutral (0=no tint, 1=max tint) */
    property real amplitude: 0.4

    /** Brightness oscillation amount (-1 = dark, 1 = bright, 0 = no change) */
    property real brightness: 0.1

    /** Whether the screen saver is active */
    property bool active: false

    /** Emitted when the screen saver starts animating */
    signal started()

    /** Emitted when the screen saver stops animating */
    signal finished()

    /** Tint mode enum */
    enum TintMode { Mix, Multiply, Colorize, Hue }


    // === Fullscreen container ===

    anchors.fill: parent
    visible: root.active


    // === Background image ===

    Loader {
        id: imageLoader
        anchors.fill: parent
        asynchronous: true
        source: root.source

        // Default: full-screen black rectangle as fallback
        Component {
            id: fallbackBg
            Rectangle {
                anchors.fill: parent
                color: "#111"
            }
        }
    }


    // === Sine-wave color overlay ===

    Rectangle {
        anchors.fill: parent
        color: root.tintColor

        // Animated opacity based on sine wave
        property real phase: (timer.running ? timer.progress : 0) * (2 * Math.PI)
        property real tintIntensity: root.amplitude * (0.5 + 0.5 * Math.sin(root.phase))
        property real brightIntensity: root.brightness * (0.5 + 0.5 * Math.sin(root.phase + Math.PI))

        opacity: root.tintMode === ScreenSaver.Mix ? root.tintIntensity :
                 root.tintMode === ScreenSaver.Multiply ? root.tintIntensity * 0.7 :
                 root.tintMode === ScreenSaver.Colorize ? root.tintIntensity * 0.5 :
                 root.tintMode === ScreenSaver.Hue ? root.tintIntensity * 0.3 : 0

        // Brightness overlay (white for brightening, black for darkening)
        Rectangle {
            anchors.fill: parent
            color: brightIntensity > 0 ? "white" : "black"
            opacity: Math.abs(brightIntensity) * 0.3
            visible: Math.abs(brightIntensity) > 0.01
        }

        BackgroundEffect {
            effect: BackgroundEffect.Colorize
            enabled: root.tintMode === ScreenSaver.Colorize || root.tintMode === ScreenSaver.Hue
            color: root.tintColor
            intensity: tintIntensity
        }
    }


    // === Animation timer ===

    Timer {
        id: timer
        running: root.active
        // Use elapsed time to compute phase — no repeat needed
        interval: 50
        triggeredOnStart: true

        onTriggered: {
            // progress goes 0→1 over `speed` seconds
            // We use elapsed / (speed * 1000) as the normalized phase
            running = true
        }
    }


    // === Continuous sine animation via QtQuick Animation ===

    NumberAnimation {
        id: sineAnim
        target: root
        property: "phase"
        from: 0
        to: 6.28318530718  // 2π
        duration: root.speed * 1000
        running: root.active
        loops: Animation.Infinite
    }


    // === Phase property (drives the sine wave) ===

    property real phase: 0

    // Use phase directly for sine calculations
    property real currentTint: root.amplitude * (0.5 + 0.5 * Math.sin(root.phase))
    property real currentBright: root.brightness * (0.5 + 0.5 * Math.sin(root.phase + Math.PI))


    // === On/Off control ===

    onActiveChanged: {
        if (root.active) {
            root.started()
        } else {
            root.finished()
        }
    }

}


import QtQuick
import QtQuick.Controls// as Controls
import Quickshell
import Quickshell.Networking
import Quickshell.Hyprland
import qs.Universe
import qs.Widgets as Widgets

// import "NetworkManager.qml"

// NetworkPanel — Wi-Fi / wired network manager popup.
// Shows network status, available Wi-Fi networks, lets you connect, disconnect,
// toggle Wi‑Fi, and enter a PSK for secured networks.
//
// Properties
//   opened          – bindable open/close (default false)
//   panelWidth      – panel width (default 360)
//   panelHeight     – panel height (default 480)
//
// Signals
//   networkActivated(networkName)  – emitted on successful connect
//   networkDisconnected()          – emitted on disconnect
//
// To-Do: Support Multiple Connections in Widget

PopupWindow {
    id: root

    property int panelWidth: 360
    property int panelHeight: 480
    property string networkFilter: ""
    property string panelSide: ""
    property Item triggerItem: null
    property var panelWindow: null

    implicitWidth: root.panelWidth
    implicitHeight: root.panelHeight
    color: "transparent"
    grabFocus: true
    visible: false

    // Anchor popup to the widget that triggered it
    readonly property string barPosition: (Theme.config.panel?.position) ?? "bottom"

    Component.onCompleted: {
        root.get_edges_and_gravity()
        root.anchor.anchoring.connect(function() {
            if (root.triggerItem && root.panelWindow) {
                root.anchor.rect.x = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).x
                root.anchor.rect.y = root.panelWindow.contentItem.mapFromItem(root.triggerItem, 0, 0).y
                root.anchor.rect.width = root.triggerItem.width
                root.anchor.rect.height = root.triggerItem.height
            }
        })
    }

    onPanelWindowChanged: {
        if (panelWindow) {
            root.anchor.window = panelWindow
        }
    }

    onVisibleChanged: {
        root.net.toggleWifiScanning(root.visible)
    }

    // ---- References ----

    readonly property var net: NetworkManager

    // ---- Connection state ----

    property var connectState: ({ status: "idle" })
    property var pendingNetwork: null
    property string passwordText: ""
    property string errorMsg: ""
    property bool showingPassword: false

    // ---- Background ----

    Rectangle {
        id: bkg

        anchors.fill: parent
        radius: 12
        color: Theme.get_color(Theme.colors.surface)
        border.width: 1
        border.color: Theme.colors.accent

        // Close on outside click
        MouseArea {
            anchors.fill: parent
            enabled: root.visible
            onClicked: visible = false
            cursorShape: Qt.PointingHandCursor
        }
    }

    // ---- Content area ----

    Column {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            topMargin: 8
        }
        spacing: 0

        // === Header: current status ===

        Rectangle {
            width: parent.width
            height: 80
            radius: 12
            color: Theme.colors.base

            Row {
                anchors { left: parent.left; top: parent.top; bottom: parent.top; leftMargin: 12; topMargin: 10 }
                spacing: 10

                // Status icon
                Text {
                    text: { // dynamic
                        if (NetworkManager.wiredConnected) return "\ue8be" // Material Symbols: ethernet
                        if (NetworkManager.activeWifiNetwork) { // Material Symbols: wifi
                            if (NetworkManager.activeWifiNetwork == null) {
                                return "\ue648"
                            }
                            if (NetworkManager.activeWifiNetwork.signalStrength <= 0.35){
                                return "\ue4ca"
                            } else if (NetworkManager.activeWifiNetwork.signalStrength <= 0.70){
                                return "\ue4d9"
                            }
                            return "\ue63e"
                        }
                        return "\ueb31" // Material Symbols: no wifi
                    }

                    // root.net.mainIcon
                    font.family: Theme.iconFont.name
                    font.pixelSize: 28
                    color: root.net.wiredConnected ? Theme.colors.green :
                           root.net.activeWifiNetwork ? Theme.colors.blue :
                           root.net.wifiEnabled ? Theme.colors.text : Theme.colors.text + "66"
                }

                Column {
                    spacing: 2

                    Text {
                        text: root.net.statusLabel
                        color: Theme.colors.text
                        font.pixelSize: 14
                        font.bold: true
                        elide: Text.ElideRight
                        width: parent ? 200 : 0
                    }

                    Text {
                        text: root.net.statusSubLabel
                        color: Theme.colors.text + "AA"
                        font.pixelSize: 11
                        visible: text !== ""
                    }
                }
            }

            // Wi‑Fi toggle (top‑right)
            Text {
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                text: root.net.wifiEnabled ? "Wi‑Fi ON" : "Wi‑Fi OFF"
                color: Theme.colors.text
                font.pixelSize: 11
                font.bold: true

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.net.toggleWifi()
                    cursorShape: Qt.PointingHandCursor
                }
            }

            // Disconnect button (when connected)
            Text {
                anchors { right: parent.right; rightMargin: 100; verticalCenter: parent.verticalCenter }
                text: "Disconnect"
                color: Theme.colors.red
                font.pixelSize: 11
                font.bold: true
                visible: root.net.wiredConnected || root.net.activeWifiNetwork

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (root.net.wiredConnected) root.net.disconnectWired()
                        else if (root.net.activeWifiNetwork) root.net.disconnectActive()
                    }
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Component.onCompleted: {
                // Don't round the bottom edge so it blends with the list below
                clip = true
            }
        }

        // === Section: Wi‑Fi Networks ===

        Rectangle {
            width: parent.width
            height: 30
            color: "transparent"
            visible: root.net.wifiAvailable

            Text {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter; leftMargin: 12 }
                text: "Available Wi‑Fi Networks"  // wifi icon
                font.family: Theme.textFont
                font.pixelSize: 14
                font.bold: true
                color: Theme.colors.text
            }

            // Scanning button
            Text {
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                text: root.net.scanning ? "Scanning..." : "Refresh"
                font.family: Theme.textFont
                font.pixelSize: 16
                color: root.net.scanning ? Theme.colors.green : Theme.colors.text
                font.bold: true

                MouseArea {
                    anchors.fill: parent
                    enabled: !root.net.scanning
                    onClicked: root.net.toggleWifiScanning(true)
                    cursorShape: Qt.PointingHandCursor
                }
            }
        }

        // === Wi‑Fi network list ===

        ListView {
            width: parent.width
            height: Math.min(root.net.wifiNetworks.length * 56, root.panelHeight - 200)
            model: root.net.wifiNetworks
            currentIndex: -1
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                required property int index
                required property var modelData

                width: parent ? parent.width : 360
                height: 56

                property var network: modelData

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        bottom: parent.bottom
                    }
                    radius: 6

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                    }

                    color: network.connected
                        ? Theme.colors.accent + "33"
                        : mouse.containsMouse ? Theme.colors.surface : "transparent"
                    border.width: network.connected ? 1 : 0
                    border.color: Theme.colors.accent
                }

                Row {
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter; leftMargin: 12 }
                    spacing: 10

                    // Icon column
                    Text {
                        text: { // dynamic
                            if (network) { // Material Symbols: wifi
                                if (network.signalStrength <= 0.35){
                                    return "\ue4ca"
                                } else if (network.signalStrength <= 0.70){
                                    return "\ue4d9"
                                }
                                return "\ue63e"
                            }
                            return "\ueb31" // Material Symbols: no wifi
                        }
                        font.family: Theme.iconFont.name
                        font.pixelSize: 20
                        color: network.connected ? Theme.colors.green :
                               network.known ? Theme.colors.yellow :
                               network.security === WifiSecurityType.Open ? Theme.colors.blue : Theme.colors.accent
                    }

                    Column {
                        spacing: 2

                        Text {
                            text: network.name || "(unknown)"
                            color: network.connected ? Theme.colors.text : Theme.colors.text
                            font.pixelSize: 13
                            font.bold: network.connected ? true : false
                            elide: Text.ElideRight
                            width: 220
                        }

                        Text {
                            text: {
                                const s = Math.round((network.signalStrength ?? 0) * 100)
                                const parts = []
                                if (s >= 0) parts.push(s + "%")
                                if (network.known) parts.push("Saved")
                                return parts.join(" · ")
                            }
                            color: Theme.colors.base
                            font.pixelSize: 10
                        }
                    }
                }

                // Connecting indicator
                Text {
                    anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    text: "\u25CF"
                    font.pixelSize: 8
                    color: Theme.colors.yellow
                    visible: network.stateChanging

                    SequentialAnimation on opacity {
                        running: visible
                        NumberAnimation { to: 0.2; duration: 500; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1; duration: 500; easing.type: Easing.InOutSine }
                        // Loop { running: visible; loops: Animation.Infinite }
                    }
                }

                // Connect button (when not connected)
                Text {
                    anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    text: network.connected ? "Connected" : "Connect"
                    font.pixelSize: 11
                    font.bold: true
                    color: network.connected ? Theme.colors.green : Theme.colors.accent
                    visible: !network.stateChanging

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (network.connected) {
                                network.disconnect()
                                root.connectState = { status: "disconnected" }
                                // root.visible = false
                            } else {
                                root.pendingNetwork = network
                                root.connectState = root.net.activateNetwork(network)
                                if (root.connectState.status === "needs-password") {
                                    root.passwordText = ""
                                    root.errorMsg = ""
                                }
                            }
                        }
                        cursorShape: Qt.PointingHandCursor
                    }
                }

                // Separator
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: Theme.colors.text + "22"
                    visible: root.net.wifiNetworks && index < root.net.wifiNetworks.length - 1
                }
            }

            property int __signalBars: 0
        }

        // === Password prompt ===

        Rectangle {
            width: parent.width
            visible: root.connectState.status === "needs-password" && root.pendingNetwork
            color: "transparent"
            height: 80

            Column {
                anchors.fill: parent
                spacing: 6
                anchors.margins: 12

                Text {
                    text: "Password for \"" + (root.pendingNetwork ? root.pendingNetwork.name : "") + "\""
                    color: Theme.colors.text
                    font.pixelSize: 12
                    font.bold: true
                }

                Row {
                    anchors { left: parent.left; right: parent.right }
                    spacing: 8

                    TextField {
                        id: pwField
                        // flexItem.fillWidth: true
                        width: parent ? parent.width - 80 : 280
                        height: 32
                        placeholderText: "Enter Wi‑Fi password"
                        echoMode: root.showingPassword ? TextField.Normal : TextField.Password
                        font.pixelSize: 13
                        background: Rectangle {
                            color: Theme.colors.base
                            border.width: 1
                            border.color: Theme.colors.accent
                            radius: 6
                        }
                        onAccepted: root.submitPassword()
                    }

                    // Show/hide toggle
                    Text {
                        text: root.showingPassword ? "👁" : "👁‍🗨"
                        font.pixelSize: 16
                        color: Theme.colors.accent

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.showingPassword = !root.showingPassword
                            cursorShape: Qt.PointingHandCursor
                        }
                    }
                }

                Row {
                    spacing: 8

                    Text {
                        text: "Connect"
                        color: Theme.colors.green
                        font.pixelSize: 13
                        font.bold: true

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.submitPassword()
                            cursorShape: Qt.PointingHandCursor
                        }
                    }

                    Text {
                        text: "Cancel"
                        color: Theme.colors.red
                        font.pixelSize: 13
                        font.bold: true

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.connectState = { status: "idle" }
                                root.pendingNetwork = null
                            }
                            cursorShape: Qt.PointingHandCursor
                        }
                    }
                }

                Text {
                    text: root.errorMsg
                    color: Theme.colors.red
                    font.pixelSize: 10
                    visible: text !== ""
                }
            }
        }

        // === Connecting state ===

        Rectangle {
            width: parent.width
            visible: root.connectState.status === "connecting"
            color: "transparent"
            height: 40

            Row {
                anchors.centerIn: parent
                spacing: 8

                Text {
                    text: "\uF3F3"  // sync icon
                    font.family: Theme.iconFont.name
                    font.pixelSize: 16
                    color: Theme.colors.blue

                    SequentialAnimation on opacity {
                        running: true
                        NumberAnimation { to: 0.2; duration: 600; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1; duration: 600; easing.type: Easing.InOutSine }
                        // Loop { running: true; loops: Animation.Infinite }
                    }
                }

                Text {
                    text: "Connecting..."
                    color: Theme.colors.text
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }

        // === Success / error toast ===

        Rectangle {
            width: parent.width
            visible: (root.connectState.status === "connected" || root.connectState.status === "disconnected")
            color: root.connectState.status === "connected" ? Theme.colors.green + "33" : Theme.colors.red + "33"
            height: 40
            radius: 0

            Text {
                anchors.centerIn: parent
                text: root.connectState.status === "connected" ? "Connected!" : "Disconnected"
                color: root.connectState.status === "connected" ? Theme.colors.green : Theme.colors.red
                font.pixelSize: 13
                font.bold: true
            }

            Timer {
                running: root.connectState.status === "connected" || root.connectState.status === "disconnected"
                interval: 2000
                onTriggered: {
                    root.connectState = { status: "idle" }
                    // if (root.connectState.status === "connected") {
                    //     root.opened = false
                    // }
                }
            }
        }
    }

    // ---- Connection state changes ----

    Connections {
        target: null

        function onActiveWifiNetworkChanged() {
            // Re‑evaluate connect state when the active network changes
            if (root.connectState.status === "connecting" || root.connectState.status === "needs-password") {
                const nw = root.net.activeWifiNetwork
                if (nw && nw.connected) {
                    root.connectState = { status: "connected" }
                } else if (nw === null && root.pendingNetwork && !root.pendingNetwork.connected) {
                    root.connectState = { status: "disconnected" }
                }
            }
        }
    }

    // ---- Methods ----

    function submitPassword() {
        if (!root.pendingNetwork) return
        if (!root.passwordText || root.passwordText.length < 8) {
            root.errorMsg = "Password must be at least 8 characters"
            return
        }
        root.errorMsg = ""
        NetworkManager.connectWithPassword(root.pendingNetwork, root.passwordText)
        root.connectState = { status: "connecting" }
    }

    // ---- Show / Hide ----

    function show() {
        visible = true
        // opened = true
    }

    function hide() {
        visible = false
        // opened = false
    }

    function toggle() {
        visible ? hide() : show()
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

    // ---- Keyboard shortcut: close ----

    Shortcut {
        sequence: "Escape"
        onActivated: root.hide()
    }

}

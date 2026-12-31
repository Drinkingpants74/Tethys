import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import Quickshell.Hyprland
import qs.Universe
import qs.Widgets as Widgets
import qs.Apps.Network

// Network & Bluetooth Settings Panel

Rectangle {
    id: root
    anchors.fill: parent
    color: Theme.get_color(Theme.colors.surface.darker(3.0))
    radius: Theme.config.settings.cornerRadius

    // Parent Row | Splits Bluetooth and Internet
    Row {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // ─────────── Left Column: Wireless Connections ───────────
        Column {
            id: networksColumn
            width: (parent.width - 16) / 2
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            Text {
                text: "Wireless Connections"
                color: Theme.colors.text
                font.pixelSize: 16
                font.bold: true
            }

            // ── Wi-Fi Toggle ──
            Row {
                width: parent.width
                height: 48
                spacing: 12

                Text {
                    text: "\ue63e"
                    font.family: Theme.iconFont.name
                    font.pixelSize: 22
                    color: NetworkManager.wifiEnabled ? Theme.colors.green : Theme.colors.text
                }

                Text {
                    text: "Wi-Fi"
                    color: Theme.colors.text
                    font.pixelSize: 14
                    font.bold: true
                }

                // Toggle button
                Widgets.Button {
                    width: 64
                    height: 32
                    text: NetworkManager.wifiEnabled ? "On" : "Off"
                    onClicked: NetworkManager.toggleWifi()
                    enabled: NetworkManager.wifiHardwareEnabled && !NetworkManager.scanning
                }
            }

            // ── Active Connections ──
            Text {
                text: "Active Connections"
                color: Theme.colors.text
                font.pixelSize: 14
                font.bold: true
                topPadding: 16
            }

            Column {
                id: activeColumn
                width: parent.width
                spacing: 8

                Repeater {
                    model: NetworkManager.connectionStatusList

                    delegate: Rectangle {
                        required property var modelData
                        required property int index

                        width: parent.width
                        height: 56
                        color: mouseArea.containsMouse ? Theme.colors.surface : Theme.colors.base
                        radius: 8

                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                // Pass both the connection entry and the network
                                root.selectedConnectionEntry = modelData
                                root.selectedNetwork = modelData.network
                            }
                        }

                        Row {
                            anchors { left: parent.left; top: parent.top; bottom: parent.bottom; leftMargin: 12 }
                            spacing: 10

                            Text {
                                text: modelData.icon
                                font.family: Theme.iconFont.name
                                font.pixelSize: 24
                                color: modelData.connected ? Theme.colors.green : Theme.colors.text + "66"
                            }

                            Column {
                                spacing: 2

                                Text {
                                    text: modelData.label
                                    color: Theme.colors.text
                                    font.pixelSize: 13
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: modelData.subLabel
                                    color: modelData.connected ? Theme.colors.green : Theme.colors.text + "66"
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        // Disconnect button when connected
                        Text {
                            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            text: "Disconnect"
                            color: Theme.colors.red
                            font.pixelSize: 11
                            font.bold: true
                            visible: modelData.connected

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    modelData.disconnect()
                                }
                                cursorShape: Qt.PointingHandCursor
                            }
                        }

                        // Separator below each item
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 1
                            color: Theme.colors.text + "22"
                            visible: index < NetworkManager.connectionStatusList.length - 1
                        }
                    }
                }
            }

            // ── Available Wi-Fi Networks ──
            Text {
                text: "Available Networks"
                color: Theme.colors.text
                font.pixelSize: 14
                font.bold: true
                topPadding: 16
            }

            Row {
                id: scanControlsRow
                width: parent.width
                height: 36
                spacing: 8

                Text {
                    text: root.isScanning ? "Scanning..." : "Tap a network to connect"
                    color: Theme.colors.text + "AA"
                    font.pixelSize: 11
                }

                Text {
                    text: "\u21BB"
                    font.family: Theme.iconFont.name
                    font.pixelSize: 16
                    color: root.isScanning ? Theme.colors.green : Theme.colors.accent

                    MouseArea {
                        anchors.fill: parent
                        enabled: !root.isScanning
                        onClicked: NetworkManager.toggleWifiScanning(true)
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }

            ListView {
                id: wifiListView
                width: parent.width
                height: Math.max(200, 350 - activeColumn.height)
                model: root.availableNetworks
                clip: true
                currentIndex: -1
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    required property int index
                    required property var modelData

                    width: parent ? parent.width : 300
                    height: 52

                    property var network: modelData
                    property bool isHovered: mouseArea2.containsMouse

                    Rectangle {
                        id: networkBg
                        anchors {
                            left: parent.left
                            right: parent.right
                            top: parent.top
                            bottom: parent.bottom
                        }
                        color: modelData.connected
                            ? Theme.colors.accent + "33"
                            : isHovered ? Theme.colors.surface : "transparent"
                        border.width: modelData.connected ? 1 : 0
                        border.color: Theme.colors.accent
                        radius: 8
                    }

                    MouseArea {
                        id: mouseArea2
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            // Always show this network's info in the right panel
                            root.selectedNetwork = modelData
                            if (!modelData.connected && !modelData.stateChanging) {
                                root.pendingNetwork = modelData
                                root.connectState = NetworkManager.activateNetwork(modelData)
                                if (root.connectState.status === "needs-password") {
                                    root.passwordText = ""
                                    root.errorMsg = ""
                                }
                            }
                        }
                        cursorShape: Qt.PointingHandCursor
                    }

                    Row {
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter; leftMargin: 12 }
                        spacing: 10

                        // Signal icon
                        Text {
                            text: {
                                if (modelData.signalStrength <= 0.35) return "\ue4ca"
                                if (modelData.signalStrength <= 0.70) return "\ue4d9"
                                return "\ue63e"
                            }
                            font.family: Theme.iconFont.name
                            font.pixelSize: 20
                            color: modelData.connected ? Theme.colors.green :
                                   modelData.security === WifiSecurityType.Open ? Theme.colors.blue : Theme.colors.accent
                        }

                        // Network name
                        Column {
                            spacing: 2

                            Text {
                                text: modelData.name || "(unknown)"
                                color: modelData.connected ? Theme.colors.green : Theme.colors.text
                                font.pixelSize: 13
                                font.bold: modelData.connected ? true : false
                                elide: Text.ElideRight
                                width: 180
                            }

                            Text {
                                text: {
                                    const s = Math.round((modelData.signalStrength ?? 0) * 100)
                                    const parts = []
                                    parts.push(s + "% signal")
                                    if (modelData.security === WifiSecurityType.Open) parts.push("Open")
                                    else if (modelData.security === WifiSecurityType.Wpa || modelData.security === WifiSecurityType.Wpa2 || modelData.security === WifiSecurityType.Wpa3) parts.push("WPA")
                                    if (modelData.known) parts.push("Saved")
                                    return parts.join(" · ")
                                }
                                color: Theme.colors.text + "88"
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
                        visible: modelData.stateChanging

                        SequentialAnimation on opacity {
                            running: visible
                            NumberAnimation { to: 0.2; duration: 500; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1; duration: 500; easing.type: Easing.InOutSine }
                        }
                    }

                    // Connected/Connect button
                    Text {
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: modelData.connected ? "Connected" : "Connect"
                        font.pixelSize: 11
                        font.bold: true
                        color: modelData.connected ? Theme.colors.green : Theme.colors.accent
                        visible: !modelData.stateChanging

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (modelData.connected) {
                                    modelData.disconnect()
                                }
                            }
                            cursorShape: Qt.PointingHandCursor
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.colors.text + "22"
                        visible: index < root.availableNetworks.length - 1
                    }
                }
            }

            // ── Password prompt ──
            Rectangle {
                width: parent.width
                height: 80
                color: "transparent"
                visible: root.connectState.status === "needs-password" && root.pendingNetwork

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
                            width: parent ? parent.width - 80 : 200
                            height: 32
                            placeholderText: "Enter Wi-Fi password"
                            echoMode: root.showingPassword ? TextField.Normal : TextField.Password
                            font.pixelSize: 13
                            background: Rectangle {
                                color: Theme.colors.base
                                border.width: 1
                                border.color: Theme.colors.accent
                                radius: 6
                            }
                            onAccepted: root.submitPassword(text)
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
                                onClicked: root.submitPassword(pwField.text)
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

            // ── Connecting toast ──
            Rectangle {
                width: parent.width
                height: 36
                color: "transparent"
                visible: root.connectState.status === "connecting"

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "\uf3f3"
                        font.family: Theme.iconFont.name
                        font.pixelSize: 14
                        color: Theme.colors.blue

                        SequentialAnimation on opacity {
                            running: true
                            NumberAnimation { to: 0.2; duration: 600; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1; duration: 600; easing.type: Easing.InOutSine }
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

            // ── Success / error toast ──
            Rectangle {
                width: parent.width
                height: 36
                color: root.connectState.status === "connected" ? Theme.colors.green + "33" : Theme.colors.red + "33"
                radius: 8
                visible: (root.connectState.status === "connected" || root.connectState.status === "disconnected")

                Text {
                    anchors.centerIn: parent
                    text: root.connectState.status === "connected" ? "Connected!" : "Disconnected"
                    color: root.connectState.status === "connected" ? Theme.colors.green : Theme.colors.red
                    font.pixelSize: 12
                    font.bold: true
                }

                Timer {
                    running: root.connectState.status === "connected" || root.connectState.status === "disconnected"
                    interval: 2000
                    onTriggered: {
                        root.connectState = { status: "idle" }
                    }
                }
            }
        }

        // ─────────── Right Column: Network Settings ───────────
        Column {
            id: settingsColumn
            width: (parent.width - 16) / 2
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            // Text {
            //     text: "Network Settings"
            //     color: Theme.colors.text
            //     font.pixelSize: 16
            //     font.bold: true
            // }

            // ── Connection status card (always visible) ──
//             Rectangle {
//                 width: parent.width
//                 height: 56
//                 color: Theme.colors.base
//                 radius: 8
//
//                 Row {
//                     anchors.fill: parent
//                     anchors.margins: 12
//                     spacing: 12
//
//                     Text {
//                         text: root.currentIcon
//                         font.family: Theme.iconFont.name
//                         font.pixelSize: 28
//                         color: root.currentIconColor
//                     }
//
//                     Column {
//                         spacing: 2
//
//                         Text {
//                             text: "Connection Status"
//                             color: Theme.colors.text + "88"
//                             font.pixelSize: 10
//                             font.bold: true
//                         }
//
//                         Text {
//                             text: root.statusText
//                             color: root.statusColor
//                             font.pixelSize: 13
//                             font.bold: true
//                         }
//                     }
//                 }
//             }

            // ── Info for the currently selected/active Wi-Fi network ──
            // Tapping a network in the left column's list populates this section
            // with that network's SSID, signal, security, frequency, etc.
            Text {
                text: root.selectedNetwork ? "Network Info" : "Network Info"
                color: Theme.colors.text
                font.pixelSize: 14
                font.bold: true
                topPadding: 20
            }

            Column {
                width: parent.width
                spacing: 0

                Repeater {
                    model: root.selectedNetworkEntries

                    Rectangle {
                        width: parent ? parent.width : 300
                        height: 48
                        color: Theme.colors.base
                        radius: 8

                        Row {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 8

                            Text {
                                text: modelData.label
                                color: Theme.colors.text + "88"
                                font.pixelSize: 12
                                width: 80
                                elide: Text.ElideRight
                            }

                            Text {
                                text: modelData.value
                                color: modelData.color || Theme.colors.text
                                font.pixelSize: 13
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 1
                            color: Theme.colors.text + "22"
                            visible: index < root.selectedNetworkEntries.length - 1
                        }
                    }
                }
            }

            // ── No network selected ──
            Rectangle {
                width: parent.width
                height: 120
                color: "transparent"
                visible: root.selectedNetworkEntries.length === 0

                Column {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "\ue3b5"  // info outline
                        font.family: Theme.iconFont.name
                        font.pixelSize: 32
                        color: Theme.colors.text + "44"
                    }

                    Text {
                        text: "Click an active connection or available network to see details"
                        color: Theme.colors.text + "88"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    // ── State ──
    property var connectState: ({ status: "idle" })
    property var pendingNetwork: null
    property string passwordText: ""
    property string errorMsg: ""
    property bool showingPassword: false
    property bool isScanning: NetworkManager.scanning

    // Selected network from available list (set when user taps a network)
    property var selectedNetwork: null
    // Selected connection entry (Ethernet/Wi-Fi card click)
    property var selectedConnectionEntry: null

    // ── Computed properties for data display ──

    // Current status icon and color (from NetworkManager)
    readonly property string currentIcon: {
        if (NetworkManager.wiredConnected) return NetworkManager.wiredIcon
        if (NetworkManager.activeWifiNetwork) return NetworkManager.wifiIcon
        if (NetworkManager.wifiEnabled) return "\uf53e"  // wifi-outline
        return "\uf603"  // wifi-off
    }
    readonly property string currentIconColor: {
        if (NetworkManager.wiredConnected) return Theme.colors.green
        if (NetworkManager.activeWifiNetwork) return Theme.colors.green
        if (NetworkManager.wifiEnabled) return Theme.colors.text + "AA"
        return Theme.colors.text + "66"
    }
    readonly property string statusText: NetworkManager.overallStatusLabel
    readonly property string statusColor: {
        if (NetworkManager.wiredConnected || NetworkManager.activeWifiNetwork) return Theme.colors.green
        return Theme.colors.text + "AA"
    }

    // Selected network detail entries — supports both Wi-Fi and wired
    // Uses selectedConnectionEntry.type to distinguish wired vs wifi, falling back
    // to available-network clicks which set selectedNetwork directly
    readonly property var selectedNetworkEntries: {
        const arr = []
        const nw = root.selectedNetwork
        if (!nw) return arr

        const isWired = (root.selectedConnectionEntry && root.selectedConnectionEntry.type === "wired")

        // ── Wi-Fi network detail entries ──
        if (!isWired && (nw.hasOwnProperty("security"))) {
            const secLabel = nw.security === WifiSecurityType.Open ? "Open" :
                             nw.security === WifiSecurityType.Wpa || nw.security === WifiSecurityType.Wpa2 ? "WPA2" :
                             nw.security === WifiSecurityType.Wpa3 ? "WPA3" :
                             nw.security === WifiSecurityType.Wep ? "WEP" : "Unknown"
            const signalPct = Math.round((nw.signalStrength ?? 0) * 100)
            const signalColor = signalPct >= 80 ? Theme.colors.green :
                                signalPct >= 50 ? Theme.colors.yellow : Theme.colors.red
            const secColor = nw.security === WifiSecurityType.Open ? Theme.colors.yellow : Theme.colors.green

            arr.push({ label: "SSID:", value: nw.name || "(unknown)" })
            arr.push({ label: "Security:", value: secLabel, color: secColor })
            arr.push({ label: "Signal:", value: signalPct + "%", color: signalColor })
            arr.push({ label: "Band:", value: nw.band === 1 ? "2.4 GHz" : nw.band === 2 ? "5 GHz" : nw.band === 3 ? "6 GHz" : "Unknown" })
            arr.push({ label: "Frequency:", value: nw.frequency ? nw.frequency / 1000 + " MHz" : "N/A" })
            arr.push({ label: "Encryption:", value: nw.security === WifiSecurityType.Open ? "None" : "AES/TKIP" })
            arr.push({ label: "BSSID:", value: nw.bssid || "N/A" })
            const entry = root.selectedConnectionEntry
            if (entry) {
                if (entry.txBitrate || entry.rxBitrate) {
                    const parts = []
                    if (entry.txBitrate) parts.push("TX: " + entry.txBitrate)
                    if (entry.rxBitrate) parts.push("RX: " + entry.rxBitrate)
                    arr.push({ label: "Bitrate:", value: parts.join(" / ") })
                }
                if (entry.linkSpeed) {
                    const speed = entry.linkSpeed
                    const speedStr = speed >= 1000 ? (speed / 1000) + " Gb/s" : speed + " Mb/s"
                    arr.push({ label: "Speed:", value: speedStr })
                }
            }
            if (nw.connected) {
                arr.push({ label: "IPv4:", value: nw.ipv4Address || "N/A" })
                arr.push({ label: "Gateway:", value: nw.gateway || "N/A" })
                arr.push({ label: "DNS:", value: nw.dnsServers ? nw.dnsServers.join(", ") : "N/A" })
            }
        }
        // ── Wired network detail entries ──
        else if (isWired) {
            const entry = root.selectedConnectionEntry
            const iface = nw.interface || (nw.hasOwnProperty("device") ? nw.device : "N/A")
            arr.push({ label: "Interface:", value: iface })
            arr.push({ label: "Status:", value: nw.connected ? "Connected" : "Disconnected" })
            if (entry && entry.linkSpeed) {
                const speed = entry.linkSpeed
                const speedStr = speed >= 1000 ? (speed / 1000) + " Gb/s" : speed + " Mb/s"
                arr.push({ label: "Speed:", value: speedStr })
            }
            if (nw.connected) {
                arr.push({ label: "IPv4:", value: nw.ipv4Address || "N/A" })
                arr.push({ label: "Gateway:", value: nw.gateway || "N/A" })
                arr.push({ label: "DNS:", value: nw.dnsServers ? nw.dnsServers.join(", ") : "N/A" })
            }
        }
        return arr
    }

    // Active connections list (from NetworkManager)
    readonly property var activeConnections: {
        const arr = []
        if (NetworkManager.wiredDevice) {
            const entry = {
                type: "wired",
                label: "Ethernet",
                connected: NetworkManager.wiredConnected,
                icon: "\ue8be",
                disconnect: function() { NetworkManager.disconnectWired() }
            }
            arr.push(entry)
        }
        if (NetworkManager.wifiDevice) {
            const entry = {
                type: "wifi",
                label: "Wi‑Fi",
                connected: !!NetworkManager.activeWifiNetwork,
                icon: "\ue63e",
                disconnect: function() { NetworkManager.disconnectActive() }
            }
            arr.push(entry)
        }
        return arr
    }

    // Available Wi-Fi networks list
    readonly property var availableNetworks: {
        if (!NetworkManager.wifiDevice) return []
        const nets = NetworkManager.wifiDevice.networks ? NetworkManager.wifiDevice.networks.values : []
        const arr = []
        for (let i = 0; i < nets.length; i++) {
            if (nets[i] && nets[i].name && nets[i].name.length > 0) {
                arr.push(nets[i])
            }
        }
        // Deduplicate by name (keep highest signal)
        const seen = {}
        const unique = []
        for (let i = 0; i < arr.length; i++) {
            const n = arr[i]
            if (seen[n.name]) {
                if ((n.signalStrength ?? 0) > (seen[n.name].signalStrength ?? 0)) {
                    seen[n.name] = n
                }
            } else {
                seen[n.name] = n
            }
        }
        for (const k in seen) {
            unique.push(seen[k])
        }
        // Sort: connected first, then by signal descending
        unique.sort(function(a, b) {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            return (b.signalStrength ?? 0) - (a.signalStrength ?? 0)
        })
        return unique
    }

    // ── Connection state changes ──
    Connections {
        target: null
        function onActiveWifiNetworkChanged() {
            if (root.connectState.status === "connecting" || root.connectState.status === "needs-password") {
                const nw = NetworkManager.activeWifiNetwork
                if (nw && nw.connected) {
                    root.connectState = { status: "connected" }
                } else if (nw === null && root.pendingNetwork && !root.pendingNetwork.connected) {
                    root.connectState = { status: "disconnected" }
                }
            }
        }
    }

    // ── Password submission ──
    function submitPassword(value) {
        if (!root.pendingNetwork) return
        if (!value) {
            root.errorMsg = "Password cannot be blank"
            return
        }
        if (value.length < 8) {
            root.errorMsg = "Password must be at least 8 characters"
            return
        }
        root.errorMsg = ""
        NetworkManager.connectWithPassword(root.pendingNetwork, value)
        root.connectState = { status: "connecting" }
    }
}

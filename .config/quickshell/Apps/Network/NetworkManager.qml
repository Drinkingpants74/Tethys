pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Io

// NetworkManager state singleton. All network info flows through here.
// Quickshell.Networking only populates under *live bindings*, so everything
// below hangs off declarative bindings (not imperative reads).

Singleton {
    id: root

    // ---- Devices ----

    readonly property var allDevices: { return Networking.devices ? Networking.devices.values : [] }

    readonly property var wifiDevices: {
        const arr = []
        for (let i = 0; i < allDevices.length; i++) {
            if (allDevices[i].type === DeviceType.Wifi) arr.push(allDevices[i])
        }
        return arr
    }

    readonly property var wiredDevices: {
        const arr = []
        for (let i = 0; i < allDevices.length; i++) {
            if (allDevices[i].type === DeviceType.Wired) arr.push(allDevices[i])
        }
        return arr
    }

    readonly property WifiDevice wifiDevice: wifiDevices.length > 0 ? wifiDevices[0] : null
    readonly property WiredDevice wiredDevice: {
        for (let i = 0; i < wiredDevices.length; i++) {
            if (wiredDevices[i].connected) return wiredDevices[i]
        }
        return wiredDevices.length > 0 ? wiredDevices[0] : null
    }

    // ---- Wi-Fi state ----

    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wifiHardwareEnabled: Networking.wifiHardwareEnabled
    readonly property bool wifiAvailable: wifiDevice !== null

    // Connected Wi-Fi network (first one that's connected)
    readonly property WifiNetwork activeWifiNetwork: {
        if (!wifiDevice) return null
        const nets = wifiDevice.networks ? wifiDevice.networks.values : []
        for (let i = 0; i < nets.length; i++) {
            if (nets[i].connected) return nets[i]
        }
        return null
    }

    // Sorted available Wi-Fi networks (connected first, then by signal)
    readonly property var wifiNetworks: {
        if (!wifiDevice) return []
        const nets = wifiDevice.networks ? wifiDevice.networks.values : []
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
                // Keep the one with higher signal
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

    readonly property bool scanning: wifiDevice ? wifiDevice.scannerEnabled : false

    // ---- Wired state ----

    readonly property bool wiredConnected: wiredDevice ? wiredDevice.connected : false
    readonly property bool wiredHasLink: wiredDevice ? wiredDevice.hasLink : false
    readonly property Network wiredNetwork: wiredDevice ? wiredDevice.network : null

    // ---- Connectivity ----

    readonly property int connectivity: Networking.connectivity

    // ---- Status labels ----

    readonly property string statusLabel: {
        if (!wifiAvailable && !wiredDevice) return "No network adapter"
        if (!wifiEnabled && !wiredConnected) return "Wi-Fi off"
        if (wiredConnected) return "Ethernet: " + (wiredNetwork ? wiredNetwork.name : "Connected")
        if (activeWifiNetwork) return activeWifiNetwork.name
        if (!wifiEnabled) return "Wi-Fi disabled"
        if (!wifiHardwareEnabled) return "Wi-Fi hardware blocked"
        return "Offline"
    }

    readonly property string statusSubLabel: {
        if (activeWifiNetwork) {
            const s = Math.round((activeWifiNetwork.signalStrength ?? 0) * 100)
            return "Signal: " + s + "%"
        }
        if (wiredConnected) {
            const mbps = wiredDevice ? wiredDevice.linkSpeed : 0
            if (mbps >= 1000) return (mbps / 1000) + " Gb/s"
            if (mbps > 0) return mbps + " Mb/s"
            return "Connected"
        }
        if (scanning) return "Scanning..."
        return ""
    }

    // ---- Wi-Fi icon (material design symbols) ----

    readonly property string wifiIcon: {
        if (!wifiAvailable || !wifiHardwareEnabled) return "\uF603"  // wifi-off
        if (!wifiEnabled) return "\uF603"  // wifi-off
        if (!activeWifiNetwork) return "\uF53E"  // wifi-strength-1-outline
        const s = activeWifiNetwork.signalStrength ?? 0
        if (s >= 0.8) return "\uF08E"  // wifi
        if (s >= 0.6) return "\uF53D"  // wifi-strength-3
        if (s >= 0.4) return "\uF53C"  // wifi-strength-2
        if (s >= 0.2) return "\uF53B"  // wifi-strength-1
        return "\uF53A"  // wifi-strength-outline
    }

    readonly property string wiredIcon: {
        if (wiredConnected && wiredHasLink) return "\uF0CF"  // lan
        if (wiredDevice && !wiredHasLink) return "\uF0D0"  // lan-disconnect
        return "\uF0CF"
    }

    readonly property string mainIcon: {
        if (wiredConnected) return wiredIcon
        return wifiIcon
    }

    // ---- Actions ----

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled
    }

    function toggleWifiScanning(on) {
        if (wifiDevice) wifiDevice.scannerEnabled = on
    }

    function activateNetwork(network) {
        if (!network) return { status: "error", message: "No network" }
        if (network.connected) return { status: "connected" }
        if (network.stateChanging) return { status: "changing" }
        if (network.known || network.security === WifiSecurityType.Open) {
            network.connect()
            return { status: "connecting" }
        }
        return { status: "needs-password" }
    }

    function connectWithPassword(network, psk) {
        if (!network) return { status: "error", message: "No network" }
        network.connectWithPsk(psk)
        return { status: "connecting" }
    }

    function disconnectActive() {
        if (activeWifiNetwork) activeWifiNetwork.disconnect()
    }

    function disconnectWired() {
        if (wiredNetwork) wiredNetwork.disconnect()
    }

    function forgetNetwork(network) {
        if (network && network.known) network.forget()
    }
}

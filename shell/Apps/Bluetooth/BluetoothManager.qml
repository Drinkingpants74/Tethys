pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Bluetooth state singleton. All bluetooth info flows through here.
// Reference all adapters and devices through this module from other GUI elements.

Singleton {
    id: root

    // ---- Adapter state ----

    readonly property BluetoothAdapter defaultAdapter: Bluetooth.defaultAdapter

    readonly property bool bluetoothAvailable: defaultAdapter !== null

    // Adapter power state
    readonly property bool enabled: defaultAdapter ? defaultAdapter.enabled : false
    readonly property bool pairable: defaultAdapter ? defaultAdapter.pairable : false
    readonly property bool discoverable: defaultAdapter ? defaultAdapter.discoverable : false
    readonly property bool scanning: defaultAdapter ? defaultAdapter.discovering : false

    // Detailed adapter state (enabling, disabled, blocked, etc.)
    readonly property int adapterState: defaultAdapter ? defaultAdapter.state : 0

    // ---- All adapters ----

    readonly property var allAdapters: Bluetooth.adapters ? Bluetooth.adapters.values : []

    // ---- Devices ----

    readonly property list<var> allDevices: {
        if (!defaultAdapter) return []
        return defaultAdapter.devices.values
    }

    readonly property list<var> allPairedDevices: {
        const list = allDevices
        const result = []
        for (let i = 0; i < list.length; i++) {
            if (list[i].paired) result.push(list[i])
        }
        return result
    }

    readonly property list<var> connectedDevices: {
        const list = allDevices
        const result = []
        for (let i = 0; i < list.length; i++) {
            if (list[i].connected) result.push(list[i])
        }
        return result
    }

    readonly property list<var> pairedButNotConnectedDevices: {
        const list = allDevices
        const result = []
        for (let i = 0; i < list.length; i++) {
            if (list[i].paired && !list[i].connected) result.push(list[i])
        }
        return result
    }

    readonly property list<var> unpairedDevices: {
        const list = allDevices
        const result = []
        for (let i = 0; i < list.length; i++) {
            if (!list[i].paired && !list[i].connected) result.push(list[i])
        }
        return result
    }

    readonly property bool anyConnected: connectedDevices.length > 0

    readonly property int connectedDeviceCount: connectedDevices.length

    // ---- Convenience accessors ----

    // First connected device, if any
    readonly property BluetoothDevice firstConnectedDevice: {
        return connectedDevices.length > 0 ? connectedDevices[0] : null
    }

    // ---- Sorted device list (connected first, then paired, then unpaired) ----

    function sortDevices(devices) {
        return devices.slice().sort(function(a, b) {
            // Connected first
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            // Paired before unpaired
            if (a.paired !== b.paired) return a.paired ? -1 : 1
            // Alphabetical by name
            const nameA = a.name || a.deviceName || ''
            const nameB = b.name || b.deviceName || ''
            return nameA.localeCompare(nameB)
        })
    }

    // ---- Status labels ----

    readonly property string statusLabel: {
        if (!bluetoothAvailable) return "No Bluetooth adapter"
        if (!enabled) return "Bluetooth disabled"
        if (connectedDeviceCount > 0) {
            return connectedDeviceCount + " device(s) connected"
        }
        return "Offline"
    }

    readonly property string adapterName: defaultAdapter ? defaultAdapter.adapterId : ""

    // ---- Actions ----

    function toggleEnabled() {
        if (!defaultAdapter) return
        defaultAdapter.enabled = !enabled
    }

    function toggleScanning() {
        if (!defaultAdapter) return
        defaultAdapter.discovering = !scanning
    }

    function setDiscoverable(state) {
        if (!defaultAdapter) return
        defaultAdapter.discoverable = state
    }

    function setPairable(state) {
        if (!defaultAdapter) return
        defaultAdapter.pairable = state
    }

    function connectDevice(device) {
        if (!device) return
        device.connect()
    }

    function disconnectDevice(device) {
        if (!device) return
        device.disconnect()
    }

    function pairDevice(device) {
        if (!device) return
        device.pair()
    }

    function cancelPairDevice(device) {
        if (!device) return
        device.cancelPair()
    }

    function forgetDevice(device) {
        if (!device) return
        device.forget()
    }

    function disconnectAll() {
        for (let i = 0; i < connectedDevices.length; i++) {
            connectedDevices[i].disconnect()
        }
    }
}

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.UPower as UPower
import qs.Universe

// import "NetworkManager.qml" as NetworkManager

Text {
    id: networkIcon

    // height: Math.round(Theme.config.panel.height * 0.85)
    // width: height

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
    font.family: Theme.iconFont.name
    font.pixelSize: Math.round(Theme.config.panel.height * 0.85)
    color: { // dynamic
        if (NetworkManager.wiredConnected) return Theme.colors.green
        if (NetworkManager.activeWifiNetwork) return Theme.colors.green
        if (NetworkManager.wifiEnabled) return Theme.colors.text
        return Theme.colors.text
    }
    MouseArea {
        anchors.fill: parent
        onClicked: parent.parent.popupRequested(networkIcon)
        // loader_NetworkPanel.item.toggle()
        cursorShape: Qt.PointingHandCursor
    }
}

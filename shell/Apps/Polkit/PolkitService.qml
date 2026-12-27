pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Polkit


Singleton {
    id: root

    signal authenticated()
    signal failed(string reason)
    signal cancelled()
    signal authFailed()

    signal getPassword(string password)

    signal getActionId(string actionId)
    signal getMessage(string message) // Auto Update `Text` to `message`
    signal getInputPrompt(string prompt)
    signal getResponseVisible(bool responseVisible)
    signal getResponseRequired(bool responseRequired) // Hide/Show `TextField`
    signal getIconName(string icon) // Use Quickshell.iconPath() to resolve the icon name to an actual file path for display
    signal getSupplementaryMessage(string suppMessage)
    signal getSupplementaryIsError(bool suppIsError)
    signal getIsActive(bool active)


    // Store connection refs so we can disconnect them when flow changes
    property var _polkitConnections: []

    function _clearPolkitConnections() {
        for (var i = 0; i < _polkitConnections.length; i++) {
            if (_polkitConnections[i] !== null) {
                _polkitConnections[i].disconnect()
            }
        }
        _polkitConnections = []
    }

    PolkitAgent {
        id: polkitAgent

        onFlowChanged: {
            // Clean up connections from previous flow
            _clearPolkitConnections()

            if (polkitAgent.flow) {
                var flow = polkitAgent.flow

                root.getIconName(flow.iconName)
                root.getActionId(flow.actionId)
                root.getMessage(flow.message)
                root.getInputPrompt(flow.inputPrompt)
                root.getResponseVisible(flow.responseVisible)
                root.getResponseRequired(flow.isResponseRequired)
                root.getSupplementaryMessage(flow.supplementaryMessage)
                root.getSupplementaryIsError(flow.supplementaryIsError)
                root.getIsActive(polkitAgent.isActive)

                var c0 = flow.inputPromptChanged.connect(function() { root.getInputPrompt(flow.inputPrompt) })
                var c1 = flow.responseVisibleChanged.connect(function() { root.getResponseVisible(flow.responseVisible) })
                var c2 = flow.isResponseRequiredChanged.connect(function() { root.getResponseRequired(flow.isResponseRequired) })
                var c3 = flow.supplementaryMessageChanged.connect(function() { root.getSupplementaryMessage(flow.supplementaryMessage) })
                var c4 = flow.supplementaryIsErrorChanged.connect(function() { root.getSupplementaryIsError(flow.supplementaryIsError) })

                _polkitConnections.push(c0, c1, c2, c3, c4)

                // Use the flow-level authenticationSucceeded/Failed signals
                // which fire atomically with the completion, before flow transitions.
                var c5 = flow.authenticationSucceeded.connect(function() {
                    root.authenticated()
                })
                var c6 = flow.authenticationFailed.connect(function() {
                    root.failed("Authentication failed")
                    root.authFailed()
                })

                _polkitConnections.push(c5, c6)
            } else {
                root.getIsActive(false)
            }
        }
    }

    onGetPassword: function(password) {
        if (polkitAgent.flow) {
            polkitAgent.flow.submit(password)
        }
    }

    onCancelled: function() {
        if (polkitAgent.flow) {
            polkitAgent.flow.cancelAuthenticationRequest()
        }
    }
}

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


    PolkitAgent {
        id: polkitAgent

        onFlowChanged: {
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

                flow.inputPromptChanged.connect(function() { root.getInputPrompt(flow.inputPrompt) })
                flow.responseVisibleChanged.connect(function() { root.getResponseVisible(flow.responseVisible) })
                flow.isResponseRequiredChanged.connect(function() { root.getResponseRequired(flow.isResponseRequired) })
                flow.supplementaryMessageChanged.connect(function() { root.getSupplementaryMessage(flow.supplementaryMessage) })
                flow.supplementaryIsErrorChanged.connect(function() { root.getSupplementaryIsError(flow.supplementaryIsError) })

                // Use the flow-level authenticationSucceeded/Failed signals
                // which fire atomically with the completion, before flow transitions.
                flow.authenticationSucceeded.connect(function() {
                    root.authenticated()
                })
                flow.authenticationFailed.connect(function() {
                    root.failed("Authentication failed")
                    root.authFailed()
                })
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

import Quickshell.Services.Polkit
import Quickshell.Services.Pam
import qs.Universe
import qs.Widgets as Widgets
import QtQuick

// ============================================================================
// PolkitDialog — a Polkit authentication dialog backed by PAM
// ============================================================================
//
// Usage:
//
//   import qs.Services
//
//   PolkitDialog {
//       id: polkitAgent
//       // Register on shell startup; it auto-listens for polkit requests
//
//       // Connect your UI trigger (e.g. a button that needs pkexec):
//       function authenticate(action, cookie, identity, response) {
//           return polkitAgent.authenticate(action, cookie, identity, response)
//       }
//   }
//
// In shell.qml:
//   PolkitDialog { id: polkitAgent }
//
// Then when polkit requests auth, a popup appears on the panel.
// ============================================================================

Item {
    id: root

    // === Customizable Properties ===

    /** PAM config name (default "polkit") */
    property string pamConfig: "polkit"

    /** PAM config directory (PiOS custom PAM) */
    property string pamConfigDirectory:  Quickshell.shellDir + "../../pam.d"

    /** Whether the polkit agent is registered with polkitd */
    readonly property bool isRegistered: polkitAgent.isRegistered

    /** Popup width */
    property int popupWidth: 280

    /** Popup corner radius */
    property int popupRadius: 12

    /** Emitted when authentication succeeds */
    signal authenticated()

    /** Emitted when authentication fails */
    signal failed(string reason)

    /** Emitted when the user cancels */
    signal cancelled()


    // === Polkit Agent ===

    PolkitAgent {
        id: polkitAgent

        onAuthenticationRequestStarted: {
            root.showDialog()
        }

        onFlowChanged: {
            if (flow) {
                flow.isCompletedChanged.connect(function() {
                    if (flow.isCompleted) {
                        if (flow.isSuccessful) {
                            root.authenticated()
                        } else if (flow.failed) {
                            root.failed("Authentication failed")
                        }
                        root.hideDialog()
                    }
                })
            }
        }
    }


    // === PAM Context ===

    PamContext {
        id: pamContext
        config: root.pamConfig
        configDirectory: root.pamConfigDirectory

        onCompleted: function(result) {
            if (result === PamResult.Success) {
                // PAM succeeded — forward to polkit if needed
            } else if (result === PamResult.Failed) {
                root.failed("PAM authentication failed")
                root.hideDialog()
            } else if (result === PamResult.Error) {
                root.failed("PAM error: " + pamContext.message)
                root.hideDialog()
            } else if (result === PamResult.MaxTries) {
                root.failed("Maximum PAM tries exceeded")
                root.hideDialog()
            }
        }

        onError: function(error) {
            root.failed("PAM error: " + PamError.toString(error))
            root.hideDialog()
        }

        onMessage: function(message, isError, responseRequired, responseVisible) {
            pamMessage.text = message
            pamMessage.isError = isError
            responseInput.visible = responseRequired
            responseInput.echoMode = responseVisible ? TextEdit.Normal : TextEdit.Password
        }
    }


    // === Popup Dialog ===

    Rectangle {
        id: dialog
        anchors.centerIn: parent
        width: root.popupWidth
        height: contentLayout.implicitHeight + 40
        radius: Theme.config.settings.cornerRadius
        color: Theme.colors.surface
        border.width: 1
        border.color: Theme.colors.accent

        // Shadow / blur effect
        layer.enabled: true
        layer.effect: BackgroundEffect {
            effect: BackgroundEffect.Blur
            enabled: true
            radius: 32
        }
        visible: false

        // Content
        Column {
            id: contentLayout
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 16
            }
            spacing: 12

            // Action description
            Text {
                width: root.popupWidth - 32
                text: flow ? flow.message : "Authentication required"
                color: Theme.colors.text
                font.pixelSize: 13
                wrapMode: Text.Wrap
            }

            // PAM message (from PAM conversation)
            Text {
                id: pamMessage
                width: root.popupWidth - 32
                text: ""
                color: flow ? (flow.supplementaryIsError ? Theme.colors.red : Theme.colors.text) : Theme.colors.text
                font.pixelSize: 12
                wrapMode: Text.Wrap
                visible: text !== ""
            }

            // Response input (password / token)
            TextField {
                id: responseInput
                width: root.popupWidth - 32
                placeholderText: "Password"
                color: Theme.colors.text
                placeholderColor: Theme.colors.text
                background: Rectangle {
                    color: Theme.colors.base
                    radius: 6
                    border.width: 1
                    border.color: Theme.colors.accent
                }
                visible: false
            }

            // Identity selector (if multiple users available)
            Row {
                visible: flow && flow.identities.length > 1
                spacing: 8

                Text {
                    text: "User: " + (flow.selectedIdentity ? flow.selectedIdentity.name : "")
                    color: Theme.colors.text
                    font.pixelSize: 12
                }
            }

            // Buttons row
            Row {
                spacing: 8
                anchors.right: parent.right

                Widgets.Button {
                    text: "Cancel"
                    btnWidth: 80
                    btnHeight: 32
                    corner_radius: 6
                    borderWidth: 1

                    onClicked: function() {
                        if (flow) flow.cancelAuthenticationRequest()
                        root.hideDialog()
                        root.cancelled()
                    }
                }

                Widgets.Button {
                    text: flow ? (flow.isResponseRequired ? "Submit" : "OK") : "OK"
                    btnWidth: 80
                    btnHeight: 32
                    corner_radius: 6
                    borderWidth: 1

                    onClicked: function() {
                        if (flow && flow.isResponseRequired) {
                            flow.submit(responseInput.text)
                        } else if (flow) {
                            flow.completed(true)
                        } else {
                            root.hideDialog()
                        }
                    }
                }
            }
        }
    }


    // === Show / Hide ===

    function showDialog() {
        dialog.visible = true
    }

    function hideDialog() {
        dialog.visible = false
    }

}

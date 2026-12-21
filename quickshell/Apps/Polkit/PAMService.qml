pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pam


Singleton {
    id: root

    signal authenticated()
    signal failed(string reason)          // Use to notify for errors
    signal authFailed()                   // PAM conversation fully done — dialog should close
    signal getPassword(string password)
    signal start()
    signal stop()
    signal getMessage(string message)     // Auto Update `Text` to `message`
    signal getResponseRequired(bool response) // Hide/Show `TextField`

    // ---- Password auth context ----
    PamContext {
        id: passwordPam
        config: "tethys-password"
        configDirectory: "/etc/pam.d/"

        onCompleted: function(result) {
            if (result === PamResult.Success) {
                root.authenticated()
            } else {
                root.authFailed()
            }
        }

        onError: function(error) {
            root.failed("PAM error: " + PamError.toString(error))
        }

        onResponseRequiredChanged: {
            root.getResponseRequired(passwordPam.responseRequired)
        }

        onPamMessage: {
            if (!passwordPam.messageIsError) {
                root.getMessage(passwordPam.message)
            }
        }
    }

    // ---- Fingerprint auth context ----
    PamContext {
        id: fingerprintPam
        config: "tethys-fingerprint"
        configDirectory: "/etc/pam.d/"

        onCompleted: function(result) {
            if (result === PamResult.Success) {
                root.authenticated()
            } else {
                root.authFailed()
            }
        }

        onError: function(error) {
            root.failed("Fingerprint error: " + PamError.toString(error))
        }

        onPamMessage: {
            if (!fingerprintPam.messageIsError) {
                root.getMessage(fingerprintPam.message)
            }
        }
    }

    // ---- Password response ----
    onGetPassword: function(password) {
        if (passwordPam.responseRequired) {
            passwordPam.respond(password)
        }
    }

    // ---- Lifecycle ----
    onStart: function() {
        passwordPam.start()
    }

    onStop: function() {
        passwordPam.abort()
        fingerprintPam.abort()
    }

    function startFingerprint() {
        fingerprintPam.start()
    }

    function stopFingerprint() {
        fingerprintPam.abort()
    }
}

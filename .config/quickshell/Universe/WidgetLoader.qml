import QtQuick
import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel

Loader {
    id: root

    property string appId: ""
    property var widgetConfig: {}
    property string panelSide: ""
    property var panelWindow: null

    property string resolvedPath: ""
    property bool manifestReady: false
    property string panelFile: ""
    property string popupFile: ""

    // Panel source — loaded immediately
    source: manifestReady && resolvedPath !== ""
        ? (Quickshell.shellDir + "/" + resolvedPath + "/" + panelFile)
        : ""

    onStatusChanged: {
        if (status === Loader.Ready && root.item && root.panelWindow) {
            Qt.callLater(function() {
                if ("panelWindow" in root.item) {
                    root.item.panelWindow = root.panelWindow
                }
            })
        }
    }

    // Popup Loader — only loads when activated via activatePopup()
    Loader {
        id: popupLoader
        property string popupSource: ""

        // Lazily load the popup file when activated
        source: popupLoader.popupSource.length > 0
            ? (Quickshell.shellDir + "/" + resolvedPath + "/" + popupLoader.popupSource)
            : ""
    }

    signal popupRequested(Item triggerItem)

    // Open the popup panel/widget
    function activatePopup(triggerItem) {
        if (popupFile.length > 0 && resolvedPath.length > 0) {
            popupLoader.popupSource = popupFile
            Qt.callLater(function() {
                if (popupLoader.item) {
                    popupLoader.item.panelSide = panelSide
                    popupLoader.item.panelWindow = panelWindow
                    if (triggerItem) {
                        popupLoader.item.triggerItem = triggerItem
                    }
                    popupLoader.item.visible = true//!popupLoader.item.visible
                }
            })
        }
    }

    Connections {
        target: root
        function onPopupRequested(triggerItem) {
            root.activatePopup(triggerItem)
        }
    }

    property string appsDir: Quickshell.shellDir + "/Apps"

    // List all subdirectories in the Apps folder
    FolderListModel {
        id: dirsModel
        folder: "file://" + root.appsDir
        nameFilters: ["*"]
        showDirs: true
        showFiles: false
        showHidden: false
        showDotAndDotDot: false
    }

    Repeater {
        model: dirsModel

        Item {
            property string dirName: dirsModel.get(index, "fileName")

            FileView {
                // Only load manifest.json if the directory name is non-empty
                path: dirName.length > 0
                    ? (root.appsDir + "/" + dirName + "/manifest.json")
                    : ""
                blockLoading: true
                printErrors: false
                onLoaded: {
                    try {
                        var m = JSON.parse(text())
                        if (m.id === root.appId) {
                            root.resolvedPath = "Apps/" + dirName
                            root.panelFile = m.panel_file || ""
                            root.popupFile = m.popup_file || ""
                            root.manifestReady = true
                        }
                    } catch (e) {
                        // Not a valid manifest
                    }
                }
                onLoadFailed: {
                    // Directory doesn't have manifest.json — skip it
                }
            }
        }
    }

    Component.onCompleted: {
        if (dirsModel.status === FolderListModel.StatusReady) {
            // FileViews start loading automatically
        }
    }
}

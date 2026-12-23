import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Shapes
import qs.Universe

Rectangle {
    id: root

    property var items: []
    property string currentItem: Theme.config.settings.timeFormat
    property bool listOpen: false
    property int itemHeight: 30
    property bool mouseDown: false

    signal itemSelected(int index)

    width: 150
    height: 35
    radius: {
        topLeftRadius = Theme.config.settings.cornerRadius
        topRightRadius = Theme.config.settings.cornerRadius
        if (root.listOpen){
            bottomLeftRadius = 0
            bottomRightRadius = 0
        } else {
            bottomLeftRadius = Theme.config.settings.cornerRadius
            bottomRightRadius = Theme.config.settings.cornerRadius
        }
    }
    color: root.mouseDown ? Theme.get_color(Theme.colors.surface) : Theme.get_color(Theme.colors.base)
    border.width: 1
    border.color: Theme.get_color(Theme.colors.accent)

    // Click area — toggles the dropdown
    MouseArea {
        id: rootClick
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onPressed: { root.mouseDown = true }
        onReleased: { root.mouseDown = false }
        onClicked: {
            root.listOpen = !root.listOpen
        }
    }

    Text {
        id: selected
        text: root.currentItem
        anchors.centerIn: parent
        color: Theme.colors.surface
        font.weight: 600
    }

    // Dropdown list background
    Rectangle {
        id: dropdownBg
        anchors.top: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.listOpen ? Math.min(root.items.length * root.itemHeight, 90) : 0
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Theme.config.settings.cornerRadius
        bottomRightRadius: Theme.config.settings.cornerRadius
        color: Theme.get_color(Theme.colors.base)
        border.width: 1
        border.color: Theme.get_color(Theme.colors.accent)
        clip: true
        z: -1
    }

    // Dropdown list
    ListView {
        id: list
        anchors.top: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.listOpen ? Math.min(root.items.length * root.itemHeight, 90) : 0
        model: root.items
        orientation: ListView.Vertical
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        z: -1

        delegate: Item {
            width: list.width
            height: root.itemHeight

            MouseArea {
                id: mouse_list
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onClicked: {
                    root.currentItem = modelData
                    root.listOpen = false
                    root.itemSelected(index)
                }
                onHoveredChanged: {
                    if (mouse_list.containsMouse) {
                        itemLabel.color = Theme.colors.surface//Theme.get_color(Theme.colors.accent)
                    } else {
                        itemLabel.color = Theme.colors.text
                    }
                }
            }

            Rectangle {
                id: itemBg
                anchors.fill: parent
                color: "transparent"
                radius: {
                    topLeftRadius = Theme.config.settings.cornerRadius
                    topRightRadius = Theme.config.settings.cornerRadius
                    bottomLeftRadius = Theme.config.settings.cornerRadius
                    bottomRightRadius = Theme.config.settings.cornerRadius
                    // if (root.listOpen){
                    //     bottomLeftRadius = 0
                    //     bottomRightRadius = 0
                    // } else {
                    // }
                }
            }

            Text {
                id: itemLabel
                anchors.centerIn: parent
                text: modelData
                color: "white"
                font.pixelSize: 14
                font.weight: 600
            }

            // Separator line between items
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: Theme.get_color(Theme.colors.border)
                visible: index < root.items.length - 1
            }
        }
    }

    // Close dropdown when clicking on the background (behind the button)
    Rectangle {
        anchors.fill: parent
        visible: root.listOpen
        color: "transparent"
        z: 10
        MouseArea {
            anchors.fill: parent
            onClicked: root.listOpen = false
        }
    }

    // Close on Escape
    Keys.onEscapePressed: {
        root.listOpen = false
    }
}

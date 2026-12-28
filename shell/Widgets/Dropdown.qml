import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Shapes
import qs.Universe

Rectangle {
    id: root

    property var items: []
    property string currentItem: Theme.config.settings.timeFormat
    property bool listOpen: false
    property bool enabled: true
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
    color: root.enabled ? (root.mouseDown ? Theme.colors.surface : Theme.get_color(Theme.colors.base)) : Theme.get_color(Theme.colors.base.darker(2))
    border.width: 1
    border.color: root.enabled ? Theme.get_color(Theme.colors.accent) : Theme.get_color(Theme.colors.accent.darker(2))

    // Click area — toggles the dropdown
    MouseArea {
        id: rootClick
        anchors.fill: parent
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onPressed: { root.mouseDown = true }
        onReleased: { root.mouseDown = false }
        onClicked: {
            if (root.enabled) {
                root.listOpen = !root.listOpen
            }
        }
    }

    Text {
        id: selected
        text: root.currentItem
        anchors.centerIn: parent
        color: root.enabled ? Theme.colors.text : Theme.colors.text.darker(2)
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
        border.color: Theme.colors.accent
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
                        itemLabel.color = Theme.colors.blue
                        itemBg.color = Theme.get_color(Theme.colors.accent)
                    } else {
                        itemLabel.color = Theme.colors.text
                        itemBg.color = "transparent"
                    }
                }
            }

            Rectangle {
                id: itemBg
                anchors.fill: parent
                anchors.leftMargin: 4
                anchors.rightMargin: 4
                anchors.topMargin: 2
                anchors.bottomMargin: 2
                color: "transparent"
                // width: Math.round(parent.width * 0.85)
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
                color: Theme.colors.text
                font.pixelSize: 14
                font.weight: 600
            }

            // Separator line between items
            // Rectangle {
            //     anchors.left: parent.left
            //     anchors.right: parent.right
            //     anchors.bottom: parent.bottom
            //     height: 1
            //     color: Theme.colors.accent
            //     visible: index < root.items.length - 1
            // }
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

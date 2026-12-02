// Quick-settings tile.
import QtQuick
import qs

Item {
    id: root

    required property string glyph
    required property string label
    required property bool active
    property var action: () => {}

    width: 104
    height: 54

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.active ? "#3Dcba6f7" : Theme.surface
        border.width: 1
        border.color: root.active ? Theme.mauve : "#00000000"

        Behavior on color {
            ColorAnimation { duration: Motion.ms(140) }
        }
        Behavior on border.color {
            ColorAnimation { duration: Motion.ms(140) }
        }
    }

    Text {
        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
        text: root.glyph
        font.family: Theme.fontFamily
        font.pixelSize: 16
        color: root.active ? Theme.base : Theme.text
    }

    Text {
        anchors {
            left: parent.left
            leftMargin: 34
            verticalCenter: parent.verticalCenter
        }
        text: root.label
        font.family: Theme.fontFamily
        font.pixelSize: 9
        color: root.active ? Theme.base : Theme.overlay
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.action()
    }
}

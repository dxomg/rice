import QtQuick
import qs

Rectangle {
    id: root

    required property bool checked
    property var onToggle: () => {}

    width: 30
    height: 16
    radius: 8
    color: root.checked ? Theme.mauve : Theme.surface
    border.width: 1
    border.color: root.checked ? Theme.mauve : Theme.overlay

    Behavior on color {
        ColorAnimation { duration: Motion.ms(140) }
    }

    Rectangle {
        x: root.checked ? 16 : 2
        anchors.verticalCenter: parent.verticalCenter
        width: 12
        height: 12
        radius: 6
        color: root.checked ? Theme.base : Theme.overlay

        Behavior on x {
            NumberAnimation { duration: Motion.ms(160); easing.type: Easing.InOutQuad }
        }
        Behavior on color {
            ColorAnimation { duration: Motion.ms(140) }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.onToggle()
    }
}

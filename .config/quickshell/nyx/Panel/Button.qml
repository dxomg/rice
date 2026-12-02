import QtQuick
import qs

Rectangle {
    id: root

    required property string label
    property bool active: false
    property var action: () => {}

    width: 46
    height: 18
    radius: 6
    color: root.active ? "#f5c2e7" : (area.containsMouse ? "#4D89dceb" : "#3389dceb")
    border.width: 1
    border.color: "#6689dceb"

    Behavior on color {
        ColorAnimation { duration: Motion.ms(140) }
    }

    Text {
        anchors.centerIn: parent
        text: root.label
        font.family: Theme.fontFamily
        font.pixelSize: 8
        color: root.active ? Theme.base : Theme.sapphire
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.action()
    }
}

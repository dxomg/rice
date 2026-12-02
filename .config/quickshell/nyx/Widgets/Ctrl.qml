import QtQuick
import qs

Item {
    id: root
    required property string glyph
    property var action: () => {}

    property real factor: 1
    width: 16 * factor
    height: 20 * factor

    Text {
        anchors.centerIn: parent
        text: root.glyph
        font.family: Theme.fontFamily
        font.pixelSize: 11 * factor
        color: Theme.pink
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.action()
    }
}

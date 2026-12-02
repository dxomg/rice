import QtQuick
import "palette.js" as Palette

Item {
    id: root

    required property string glyph
    property var action: () => {}

    width: 18
    height: 20

    Text {
        anchors.centerIn: parent
        text: root.glyph
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
        color: Palette.ink
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.action()
    }
}

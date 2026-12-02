import QtQuick

Item {
    id: root

    required property string glyph
    property color glyphColor: "#9C5F4F"
    property var action: () => {}

    width: 28
    height: 28

    Text {
        anchors.centerIn: parent
        text: root.glyph
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 14
        color: root.glyphColor
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.action()
    }
}

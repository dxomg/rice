// Small Nerd-Font glyph button used by the media island.
import QtQuick
import qs

Text {
    id: root

    property var action: () => {}
    property color glyphColor: Theme.sapphire

    width: 12
    font.family: Theme.fontFamily
    font.pixelSize: 11
    color: area.containsMouse ? Qt.lighter(glyphColor, 1.35) : glyphColor
    horizontalAlignment: Text.AlignHCenter

    Behavior on color {
        ColorAnimation { duration: Motion.ms(120) }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.action()
    }
}

import QtQuick
import qs
import "palette.js" as Palette

Item {
    id: root

    required property string glyph
    required property string label
    required property bool active
    property var action: () => {}

    width: 130
    height: 34

    Text {
        anchors {
            left: parent.left
            leftMargin: 6
            verticalCenter: parent.verticalCenter
        }
        text: root.glyph
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 13
        color: root.active ? Palette.accent : Palette.inkSoft

        Behavior on color {
            ColorAnimation { duration: Motion.ms(140) }
        }
    }

    Text {
        anchors {
            left: parent.left
            leftMargin: 28
            verticalCenter: parent.verticalCenter
        }
        text: root.label
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
        color: root.active ? Palette.accent : Palette.inkSoft

        Behavior on color {
            ColorAnimation { duration: Motion.ms(140) }
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 2
        color: Palette.highlight
        visible: root.active
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.action()
    }
}

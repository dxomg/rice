import QtQuick
import "palette.js" as Palette

Rectangle {
    id: root

    required property string glyph
    required property string label
    required property string value

    width: 196
    height: parent.height
    radius: 12
    color: Palette.card
    border.width: 1
    border.color: Palette.border

    Column {
        anchors.centerIn: parent
        width: 164
        spacing: 14

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.glyph
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 28
            color: Palette.accent
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 9
            color: Palette.inkSoft
        }

        Text {
            width: parent.width
            text: root.value
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            color: Palette.ink
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }
}

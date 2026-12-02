import QtQuick
import qs

Item {
    id: root
    required property int value
    required property string label

    property real factor: 1
    width: 44 * factor
    height: 60 * factor

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.value + "%"
        font.family: Theme.fontFamily
        font.pixelSize: 14 * factor
        color: Theme.text
    }

    Text {
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
        }
        text: root.label
        font.family: Theme.fontFamily
        font.pixelSize: 8 * factor
        color: Theme.overlay
    }
}

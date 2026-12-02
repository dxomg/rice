// One floating pill. Auto-sizes to its contents so the centre island stays
// truly centred even when the media/date view changes width.
import QtQuick
import qs

Rectangle {
    id: root

    // Consumers put their items in this list, which is laid out by `row`.
    property alias rowData: row.data
    property var clicked: () => {}

    implicitWidth: row.implicitWidth + 16
    implicitHeight: Theme.islandHeight

    color: hover.containsMouse ? Theme.islandHover : Theme.islandBg
    radius: Theme.islandRadius
    border.width: 1
    border.color: Theme.islandBorder

    Behavior on color {
        ColorAnimation { duration: Motion.ms(120) }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        z: -1
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

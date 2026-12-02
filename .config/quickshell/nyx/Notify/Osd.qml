// OSD card content (hosted in a PopupWindow on the bar).
import QtQuick
import qs
import qs.Common

Item {
    id: root

    width: 190
    height: 50

    EnterAnimation {
        id: enter
        target: root
        duration: 160
        fromScale: 0.96
    }
    Connections {
        target: Notify
        function onOsdVisibleChanged() {
            if (Notify.osdVisible)
                enter.play();
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: "#EE1e1e2e"
        border.width: 1
        border.color: Theme.islandBorder

        Row {
            anchors.centerIn: parent
            spacing: 10

            Text {
                text: Notify.osdGlyph
                font.family: Theme.fontFamily
                font.pixelSize: 18
                color: Theme.mauve
            }

            Text {
                text: Notify.osdText
                font.family: Theme.fontFamily
                font.pixelSize: 12
                color: Theme.text
            }
        }
    }
}

import QtQuick
import Quickshell
import qs
import qs.Widgets

Item {
    id: root

    property var hostWindow: null

    width: 220
    height: 110

    WidgetCard {
        id: card
        hostWindow: root.hostWindow
        widgetName: "clock"
        anchors.fill: parent

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, "h:mm AP")
            font.family: Theme.fontFamily
            font.pixelSize: 26 * card.scaleFactor
            color: card.contentText
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.date, "ddd, d MMM")
            font.family: Theme.fontFamily
            font.pixelSize: 10 * card.scaleFactor
            color: card.contentDim
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: WidgetState.mode.toUpperCase()
            font.family: Theme.fontFamily
            font.pixelSize: 8 * card.scaleFactor
            color: Theme.pink
        }
    }
}

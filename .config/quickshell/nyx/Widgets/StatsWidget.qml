import QtQuick
import qs
import qs.Dashboard
import qs.Widgets

Item {
    id: root

    property var hostWindow: null

    width: 220
    height: 110

    WidgetCard {
        id: card
        hostWindow: root.hostWindow
        widgetName: "stats"
        anchors.fill: parent

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 24 * card.scaleFactor

            StatRing { value: Info.cpu; label: "CPU"; factor: card.scaleFactor; textColor: card.contentText; dimColor: card.contentDim }
            StatRing { value: Info.mem; label: "MEM"; factor: card.scaleFactor; textColor: card.contentText; dimColor: card.contentDim }
            StatRing { value: Info.gpu; label: "GPU"; factor: card.scaleFactor; textColor: card.contentText; dimColor: card.contentDim }
        }
    }
}

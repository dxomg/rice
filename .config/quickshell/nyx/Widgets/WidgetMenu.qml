import QtQuick
import qs

Item {
    id: root

    width: 160
    height: 126

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#F01e1e2e"
        border.width: 1
        border.color: Theme.islandBorder
    }

    Column {
        anchors {
            fill: parent
            margins: 6
        }
        spacing: 2

        component MenuRow: Item {
            id: row
            required property string label
            property var action: () => {}
            width: 148
            height: 22

            Text {
                anchors {
                    left: parent.left
                    leftMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                text: row.label
                font.family: Theme.fontFamily
                font.pixelSize: 9
                color: Theme.text
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    row.action();
                    WidgetState.closeContext();
                }
            }
        }

        MenuRow {
            label: WidgetState.enabled[WidgetState.contextWidget] ? "Hide widget" : "Show widget"
            action: () => WidgetState.toggleWidget(WidgetState.contextWidget)
        }
        MenuRow {
            label: WidgetState.cardVisible[WidgetState.contextWidget] ? "Hide card" : "Show card"
            action: () => WidgetState.toggleCard(WidgetState.contextWidget)
        }
        MenuRow {
            label: WidgetState.pinned[WidgetState.contextWidget] ? "Unpin" : "Pin"
            action: () => WidgetState.togglePin(WidgetState.contextWidget)
        }
        MenuRow {
            label: "Reset size / position"
            action: () => WidgetState.resetWidget(WidgetState.contextWidget)
        }
        MenuRow {
            label: "Close"
            action: () => {}
        }
    }
}

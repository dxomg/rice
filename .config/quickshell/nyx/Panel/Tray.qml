// Status Notifier Item (system tray) row.
import QtQuick
import Quickshell.Services.SystemTray
import qs

Row {
    id: root
    spacing: 8

    Repeater {
        model: SystemTray.items

        delegate: Image {
            required property var modelData

            source: modelData.icon
            width: 18
            height: 18
            fillMode: Image.PreserveAspectFit
            smooth: true

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton)
                        parent.modelData.secondaryActivate()
                    else
                        parent.modelData.activate()
                }
            }
        }
    }
}

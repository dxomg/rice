// Notification card stack (content only; hosted in a PopupWindow on the bar).
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.Common

Item {
    id: root

    width: 340
    implicitHeight: column.implicitHeight

    EnterAnimation {
        id: enter
        target: root
        duration: 180
        fromScale: 0.98
    }
    Connections {
        target: Notify
        function onCountChanged() {
            if (Notify.count === 1)
                enter.play();
        }
    }

    Column {
        id: column
        width: parent.width
        spacing: 8

        Repeater {
            model: Notify.model

            delegate: Rectangle {
                id: card
                width: 340
                height: inner.implicitHeight + 20
                radius: 10
                color: area.containsMouse ? "#F2313244" : "#EE1e1e2e"
                border.width: 1
                border.color: Theme.islandBorder

                opacity: model.closing ? 0 : 1
                scale: model.closing ? 0.97 : 1
                transformOrigin: Item.Center

                Behavior on opacity {
                    NumberAnimation { duration: Motion.ms(180); easing.type: Easing.InQuad }
                }
                Behavior on scale {
                    NumberAnimation { duration: Motion.ms(180); easing.type: Easing.InQuad }
                }
                Behavior on color {
                    ColorAnimation { duration: Motion.ms(140) }
                }

                Column {
                    id: inner
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 10
                    }
                    spacing: 4

                    Row {
                        width: parent.width
                        spacing: 8

                        Image {
                            source: Quickshell.iconPath(model.iconName || "", true)
                            width: 18
                            height: 18
                            fillMode: Image.PreserveAspectFit
                            visible: source !== ""
                        }

                        Text {
                            text: model.app || "Notification"
                            font.family: Theme.fontFamily
                            font.pixelSize: 9
                            color: Theme.mauve
                            width: parent.width - 24
                            elide: Text.ElideRight
                        }
                    }

                    Text {
                        width: parent.width
                        text: model.title
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                        color: Theme.text
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: model.bodyText
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        color: Theme.overlay
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                    }
                }

                function close(): void {
                    if (model.closing)
                        return;
                    Notify.dismiss(model.nid);
                    removeTimer.restart();
                }

                Timer {
                    interval: model.timeout > 0 ? model.timeout : 5000
                    running: true
                    onTriggered: card.close()
                }

                Timer {
                    id: removeTimer
                    interval: Motion.ms(180)
                    onTriggered: Notify.finalizeDismiss(model.nid)
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    enabled: !model.closing
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.close()
                }

                Text {
                    anchors {
                        right: parent.right
                        top: parent.top
                        rightMargin: 8
                        topMargin: 6
                    }
                    text: "✕"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    color: Theme.overlay
                    z: 2

                    MouseArea {
                        anchors.fill: parent
                        onClicked: card.close()
                    }
                }
            }
        }
    }
}

// Fullscreen lock surface, one per connected monitor.
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Scope {
    Variants {
        model: Quickshell.screens

        FloatingWindow {
            id: lock
            required property var modelData

            title: "nyx-lock-" + modelData.name
            screen: modelData
            visible: Ui.locked
            color: "#181825"
            surfaceFormat.opaque: true

            Rectangle {
                anchors.fill: parent
                color: "#181825"
            }

            Rectangle {
                width: 360
                height: 300
                anchors.centerIn: parent
                radius: 16
                color: "#EE1e1e2e"
                border.width: 1
                border.color: Theme.islandBorder

                Column {
                    anchors {
                        fill: parent
                        margins: 28
                    }
                    spacing: 16

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Stats.clockTime
                        font.family: Theme.fontFamily
                        font.pixelSize: 30
                        color: Theme.text
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Stats.clockDate
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        color: Theme.overlay
                    }

                    Item {
                        width: parent.width
                        height: 40

                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: Theme.surface
                        }

                        TextInput {
                            id: password
                            anchors {
                                fill: parent
                                leftMargin: 12
                                rightMargin: 12
                                verticalCenter: parent.verticalCenter
                            }
                            echoMode: TextInput.Password
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            color: Theme.text
                            selectionColor: Theme.mauve
                            selectedTextColor: Theme.base
                            focus: true

                            onVisibleChanged: if (visible) forceActiveFocus()
                            Component.onCompleted: forceActiveFocus()
                            onAccepted: {
                                Auth.attempt(text);
                                text = "";
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Auth.message
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        color: Auth.messageIsError ? Theme.red : Theme.overlay
                        visible: text !== ""
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Enter password to unlock"
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        color: Theme.overlay
                    }
                }
            }

            Process { id: setup }

            onVisibleChanged: {
                if (visible) {
                    Auth.reset();
                    password.forceActiveFocus();
                    setup.exec([
                        "sh",
                        Qt.resolvedUrl("../scripts/lock-setup.sh").toString().replace("file://", ""),
                        modelData.name
                    ]);
                }
            }
        }
    }
}

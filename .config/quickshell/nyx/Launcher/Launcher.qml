// Native app launcher (replaces rofi). Uses DesktopEntries + ScriptModel.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.Common

FloatingWindow {
    id: root

    title: "nyx-launcher"
    // Stay present until the close animation has finished.
    property bool present: false
    visible: root.present

    implicitWidth: 640
    implicitHeight: 480
    minimumSize: Qt.size(520, 380)
    color: "transparent"
    surfaceFormat.opaque: false

    readonly property string query: search.text.trim().toLowerCase()
    readonly property var results: {
        const all = DesktopEntries.applications.values;
        const matches = all.filter(app => {
            if (!root.query)
                return true;
            return (app.name || "").toLowerCase().includes(root.query)
                || (app.genericName || "").toLowerCase().includes(root.query)
                || (app.comment || "").toLowerCase().includes(root.query);
        });
        return matches.slice(0, 40);
    }

    ScriptModel {
        id: apps
        values: root.results
    }

    Connections {
        target: Ui
        function onLauncherOpenChanged() {
            if (Ui.launcherOpen) {
                if (exit.running) {
                    exit.stop();
                    bg.opacity = 1;
                    bg.scale = 1;
                    contentColumn.opacity = 1;
                    contentColumn.scale = 1;
                }
                root.present = true;
                search.text = "";
                list.currentIndex = 0;
                enterBg.play();
                enterContent.play();
            } else if (root.present) {
                if (!Motion.enabled) {
                    root.present = false;
                    return;
                }
                exit.restart();
            }
        }
    }

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: 16
        color: "#F01e1e2e"
        border.width: 1
        border.color: Theme.islandBorder
    }

    Column {
        id: contentColumn
        anchors {
            fill: parent
            margins: 16
        }
        spacing: 12

        // ---- search row ----
        Item {
            width: parent.width
            height: 40

            Rectangle {
                anchors.fill: parent
                radius: 10
                color: Theme.surface
            }

            Text {
                id: hint
                anchors {
                    left: parent.left
                    leftMargin: 12
                    verticalCenter: parent.verticalCenter
                }
                text: "Search"
                font.family: Theme.fontFamily
                font.pixelSize: 12
                color: Theme.overlay
                visible: search.text === ""
            }

            TextInput {
                id: search
                anchors {
                    left: parent.left
                    leftMargin: search.text === "" ? 80 : 12
                    right: parent.right
                    rightMargin: 12
                    verticalCenter: parent.verticalCenter
                }
                font.family: Theme.fontFamily
                font.pixelSize: 12
                color: Theme.text
                selectionColor: Theme.mauve
                selectedTextColor: Theme.base
                focus: true

                onVisibleChanged: {
                    if (visible) {
                        text = "";
                        list.currentIndex = 0;
                        forceActiveFocus();
                    }
                }
                Component.onCompleted: forceActiveFocus()

                Keys.onEscapePressed: Ui.setLauncher(false)
                Keys.onDownPressed: list.incrementCurrentIndex()
                Keys.onUpPressed: list.decrementCurrentIndex()
                Keys.onReturnPressed: {
                    const app = apps.values[list.currentIndex];
                    if (app) {
                        app.execute();
                        Ui.setLauncher(false);
                    }
                }
            }
        }

        // ---- results ----
        ListView {
            id: list
            width: parent.width
            height: parent.height - 52
            model: apps
            clip: true
            spacing: 4
            currentIndex: 0
            focus: true

            delegate: Rectangle {
                id: row
                width: ListView.view.width
                height: 48
                radius: 8
                color: ListView.isCurrentItem ? "#3Dcba6f7" : "#00000000"

                required property var modelData
                readonly property string iconSource: Quickshell.iconPath(modelData.icon || "", true)

                IconImage {
                    id: appIcon
                    anchors {
                        left: parent.left
                        leftMargin: 10
                        verticalCenter: parent.verticalCenter
                    }
                    implicitSize: 22
                    visible: row.iconSource !== ""
                    source: row.iconSource
                }

                Text {
                    anchors {
                        left: appIcon.left
                        verticalCenter: parent.verticalCenter
                    }
                    width: 22
                    visible: row.iconSource === ""
                    text: ""
                    font.family: Theme.fontFamily
                    font.pixelSize: 16
                    color: ListView.isCurrentItem ? Theme.base : Theme.overlay
                    horizontalAlignment: Text.AlignHCenter
                }

                Column {
                    anchors {
                        left: appIcon.right
                        leftMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 2
                    Text {
                        text: modelData.name || modelData.id
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        color: ListView.isCurrentItem ? Theme.base : Theme.text
                    }
                    Text {
                        text: modelData.comment || modelData.genericName || ""
                        font.family: Theme.fontFamily
                        font.pixelSize: 8
                        color: ListView.isCurrentItem ? Theme.base : Theme.overlay
                        visible: text !== ""
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        list.currentIndex = index;
                        modelData.execute();
                        Ui.setLauncher(false);
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: list.count === 0
                text: "No applications found"
                font.family: Theme.fontFamily
                font.pixelSize: 11
                color: Theme.overlay
            }
        }
    }

    EnterAnimation {
        id: enterBg
        target: bg
        duration: 200
        fromScale: 1
    }
    EnterAnimation {
        id: enterContent
        target: contentColumn
        duration: 200
        fromScale: 1
    }

    ParallelAnimation {
        id: exit
        running: false
        NumberAnimation { target: bg; property: "opacity"; to: 0; duration: Motion.ms(180); easing.type: Easing.InQuad }
        NumberAnimation { target: contentColumn; property: "opacity"; to: 0; duration: Motion.ms(180); easing.type: Easing.InQuad }
        NumberAnimation { target: bg; property: "scale"; to: 0.98; duration: Motion.ms(180); easing.type: Easing.InQuad }
        NumberAnimation { target: contentColumn; property: "scale"; to: 0.98; duration: Motion.ms(180); easing.type: Easing.InQuad }
        onFinished: root.present = false
    }
}

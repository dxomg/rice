// Searchable wallpaper thumbnail grid for Quick Settings.
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Item {
    id: root

    width: 336
    implicitHeight: 60 + 180

    readonly property string script: Qt.resolvedUrl("../scripts/wallpapers.sh").toString().replace("file://", "")
    property var items: []
    property string query: ""

    Process {
        id: listProc
        command: ["sh", root.script]
        stdout: StdioCollector {
            onStreamFinished: {
                root.items = text.split("\n").filter(path => path.indexOf("/") === 0);
            }
        }
        Component.onCompleted: running = true
    }

    Process { id: applyProc }

    function apply(path: string): void {
        applyProc.exec(["feh", "--bg-fill", path, path]);
        Ui.showWallpaperTransition(path);
    }

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
        }
        height: 40
        radius: 8
        color: Theme.surface

        TextInput {
            id: search
            anchors {
                fill: parent
                leftMargin: 10
                rightMargin: 10
                verticalCenter: parent.verticalCenter
            }
            font.family: Theme.fontFamily
            font.pixelSize: 10
            color: Theme.text
            onTextChanged: root.query = text
        }

        Text {
            anchors {
                left: parent.left
                leftMargin: 10
                verticalCenter: parent.verticalCenter
            }
            text: "Search wallpapers"
            font.family: Theme.fontFamily
            font.pixelSize: 10
            color: Theme.overlay
            visible: search.text === ""
        }
    }

    Flickable {
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            topMargin: 48
            bottom: parent.bottom
        }
        clip: true
        contentWidth: grid.width
        contentHeight: grid.implicitHeight

        Grid {
            id: grid
            width: parent.width
            columns: 4
            spacing: 4

            Repeater {
                model: ScriptModel {
                    values: root.items.filter(path => path.toLowerCase().includes(root.query.toLowerCase())).slice(0, 80)
                }

                delegate: Item {
                    width: 78
                    height: 56

                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: Theme.base
                        border.width: 1
                        border.color: Theme.islandBorder
                    }

                    Image {
                        anchors {
                            left: parent.left
                            right: parent.right
                            top: parent.top
                            margins: 3
                        }
                        height: 40
                        source: "file://" + modelData
                        fillMode: Image.PreserveAspectCrop
                        clip: true
                        asynchronous: true
                        // Decode at thumbnail size instead of loading the full
                        // multi-megapixel wallpaper into RAM for a 78x40 preview.
                        sourceSize: Qt.size(160, 92)
                        cache: false
                    }

                    Text {
                        anchors {
                            left: parent.left
                            right: parent.right
                            bottom: parent.bottom
                            bottomMargin: 2
                        }
                        text: modelData.split("/").pop()
                        font.family: Theme.fontFamily
                        font.pixelSize: 7
                        color: Theme.overlay
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.apply(modelData)
                    }
                }
            }
        }
    }
}

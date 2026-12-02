// Dynamic workspace pills: only workspaces that exist, labelled by the app
// currently on them (number as a fallback).
import QtQuick
import Quickshell
import Quickshell.I3
import qs
import qs.Bar

Island {
    id: root

    rowData: [
    Repeater {
        model: ScriptModel {
            values: [...I3.workspaces.values].sort((a, b) => a.number - b.number)
        }

        delegate: Item {
            id: pill

            required property var modelData
            readonly property var ws: modelData
            readonly property int num: ws.number
            readonly property string label: WorkspaceInfo.icons[num] || String(num)

            width: 30
            height: 18

            Rectangle {
                anchors.fill: parent
                radius: 5
                border.width: 0
                color: pill.ws.urgent ? Theme.red
                    : pill.ws.focused ? Theme.pink
                    : pill.ws.active ? Theme.surface
                    : "transparent"
            }

            Text {
                anchors.centerIn: parent
                text: pill.label
                font.family: Theme.fontFamily
                font.pixelSize: 10
                color: pill.ws.urgent || pill.ws.focused ? Theme.base
                    : pill.ws.active ? Theme.text
                    : Theme.overlay
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: I3.dispatch("workspace number " + pill.num)
                onWheel: wheel => {
                    const nums = I3.workspaces.values.map(w => w.number).sort((a, b) => a - b);
                    if (nums.length === 0)
                        return;
                    const delta = wheel.angleDelta.y > 0 ? 1 : -1;
                    const idx = Math.max(0, nums.indexOf(pill.num));
                    const next = nums[(idx + delta + nums.length) % nums.length];
                    I3.dispatch("workspace number " + next);
                }
            }
        }
    }
    ]
}

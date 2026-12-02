import QtQuick
import "palette.js" as Palette

Item {
    id: root

    required property int value
    required property string name

    width: 34
    height: 62

    readonly property real pct: Math.min(1, Math.max(0, root.value / 100))

    Canvas {
        id: ring
        width: 34
        height: 34
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
        }

        onPaint: {
            const ctx = getContext("2d");
            const cx = width / 2;
            const cy = height / 2;
            const r = 13;
            ctx.clearRect(0, 0, width, height);
            ctx.lineWidth = 4;
            ctx.lineCap = "round";

            ctx.strokeStyle = Palette.track;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.stroke();

            if (root.pct > 0) {
                ctx.strokeStyle = Palette.accent;
                ctx.beginPath();
                ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * root.pct);
                ctx.stroke();
            }
        }
    }

    Connections {
        target: root
        function onValueChanged() { ring.requestPaint(); }
    }

    Text {
        anchors.centerIn: ring
        text: root.value + "%"
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 7
        color: Palette.ink
    }

    Text {
        anchors {
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
        }
        text: root.name
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
        color: Palette.inkSoft
    }
}

import QtQuick
import qs

Item {
    id: root

    required property int value
    required property string label
    property real factor: 1
    property color textColor: Theme.text
    property color dimColor: Theme.overlay

    width: 60 * factor
    height: 76 * factor

    onValueChanged: ring.requestPaint()
    onFactorChanged: ring.requestPaint()

    Canvas {
        id: ring
        width: 56 * root.factor
        height: 56 * root.factor
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
        }

        onPaint: {
            const ctx = getContext("2d");
            const cx = width / 2;
            const cy = height / 2;
            const radius = 21 * root.factor;
            const pct = Math.max(0, Math.min(1, root.value / 100));
            ctx.clearRect(0, 0, width, height);
            ctx.lineWidth = 6 * root.factor;
            ctx.lineCap = "round";

            ctx.strokeStyle = Theme.surface;
            ctx.beginPath();
            ctx.arc(cx, cy, radius, 0, Math.PI * 2);
            ctx.stroke();

            if (pct > 0) {
                ctx.strokeStyle = Theme.mauve;
                ctx.beginPath();
                ctx.arc(cx, cy, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * pct);
                ctx.stroke();
            }
        }
    }

    Text {
        anchors.centerIn: ring
        text: root.value + "%"
        font.family: Theme.fontFamily
        font.pixelSize: 11 * root.factor
        color: textColor
    }

    Text {
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
        }
        text: root.label
        font.family: Theme.fontFamily
        font.pixelSize: 8 * root.factor
        color: dimColor
    }
}

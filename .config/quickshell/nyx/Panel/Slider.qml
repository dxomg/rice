// Minimal custom slider (no Qt Controls styling surprises on X11).
import QtQuick
import qs

Item {
    id: root

    required property real value
    property color activeColor: Theme.mauve
    property var setValue: v => {}

    implicitHeight: 22

    Rectangle {
        id: track
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        height: 6
        radius: 3
        color: Theme.surface
    }

    Rectangle {
        anchors {
            left: track.left
            verticalCenter: track.verticalCenter
        }
        width: track.width * Math.max(0, Math.min(1, root.value))
        height: track.height
        radius: track.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#cba6f7" }
            GradientStop { position: 1.0; color: "#f5c2e7" }
        }
    }

    Rectangle {
        id: handle
        x: track.width * Math.max(0, Math.min(1, root.value)) - 6
        anchors.verticalCenter: track.verticalCenter
        width: 12
        height: 12
        radius: 6
        color: "#f5c2e7"
    }

    MouseArea {
        anchors.fill: parent
        onPressed: mouse => setFromX(mouse.x)
        onPositionChanged: mouse => { if (pressed) setFromX(mouse.x); }

        function setFromX(x: real): void {
            root.setValue(Math.max(0, Math.min(1, x / root.width)));
        }
    }
}

// Reusable fade/scale-in for popup content. Call play() when the surface opens.
import QtQuick
import qs

Item {
    id: root

    property Item target: null
    property int duration: 180
    property real fromScale: 0.97

    function play(): void {
        const item = root.target;
        if (!item)
            return;
        if (!Motion.enabled) {
            item.opacity = 1;
            item.scale = 1;
            return;
        }
        item.opacity = 0;
        item.scale = root.fromScale;
        fade.restart();
    }

    ParallelAnimation {
        id: fade
        running: false
        NumberAnimation {
            target: root.target
            property: "opacity"
            to: 1
            duration: root.duration
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: root.target
            property: "scale"
            to: 1
            duration: root.duration
            easing.type: Easing.OutQuad
        }
    }
}

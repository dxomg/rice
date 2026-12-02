// Reusable fade/scale-out for popup content. Call play() when the surface
// closes, then hide/destroy it from onDone. Motion.off makes this instant.
import QtQuick
import qs

Item {
    id: root

    property Item target: null
    property int duration: 180
    property real toScale: 0.98

    signal done()

    function play(): void {
        if (!root.target || !Motion.enabled) {
            root.done();
            return;
        }
        fade.restart();
    }

    function stop(): void { fade.stop(); }

    ParallelAnimation {
        id: fade
        running: false
        NumberAnimation {
            target: root.target
            property: "opacity"
            to: 0
            duration: root.duration
            easing.type: Easing.InQuad
        }
        NumberAnimation {
            target: root.target
            property: "scale"
            to: root.toScale
            duration: root.duration
            easing.type: Easing.InQuad
        }
        onFinished: root.done()
    }
}

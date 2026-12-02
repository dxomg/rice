// Crossfade content for the wallpaper-change popup.
import QtQuick
import qs

Item {
    id: root

    Image {
        id: art
        anchors.fill: parent
        source: Ui.wallpaperTransition
        fillMode: Image.PreserveAspectCrop
        opacity: 0
    }

    SequentialAnimation {
        running: root.visible
        loops: 1
        NumberAnimation { target: art; property: "opacity"; from: 0; to: 1; duration: 250 }
        PauseAnimation { duration: 250 }
        NumberAnimation { target: art; property: "opacity"; from: 1; to: 0; duration: 350 }
    }
}

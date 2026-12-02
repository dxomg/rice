import QtQuick
import Quickshell.Services.Mpris
import qs
import qs.Widgets

Item {
    id: root

    property var hostWindow: null

    width: 260
    height: 110

    WidgetCard {
        id: card
        hostWindow: root.hostWindow
        widgetName: "media"
        anchors.fill: parent

        readonly property var player: {
            const all = Mpris.players.values;
            const playing = all.filter(p => p.isPlaying);
            return playing.length > 0 ? playing[0] : (all.length > 0 ? all[0] : null);
        }

        Rectangle {
            width: 72 * card.scaleFactor
            height: 72 * card.scaleFactor
            anchors.horizontalCenter: parent.horizontalCenter
            radius: 9 * card.scaleFactor
            color: Theme.surface
            clip: true

            // Grow smoothly while hovered, without disturbing the widget layout.
            scale: artHover.containsMouse ? 1.18 : 1
            transformOrigin: Item.Center
            Behavior on scale {
                NumberAnimation { duration: Motion.ms(180); easing.type: Easing.InOutQuad }
            }

            Image {
                anchors.fill: parent
                source: card.player && card.player.trackArtUrl ? card.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                clip: true
                asynchronous: true
            }

            MouseArea {
                id: artHover
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton // let clicks fall through to widget dragging
            }
        }

        Text {
            width: parent.width
            text: card.player && card.player.trackTitle ? card.player.trackTitle : "No media playing"
            font.family: Theme.fontFamily
            font.pixelSize: 11 * card.scaleFactor
            color: card.contentText
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: card.player && card.player.trackArtist ? card.player.trackArtist : "—"
            font.family: Theme.fontFamily
            font.pixelSize: 9 * card.scaleFactor
            color: card.contentDim
            elide: Text.ElideRight
        }
        Row {
            spacing: 16 * card.scaleFactor
            anchors.horizontalCenter: parent.horizontalCenter

            Ctrl {
                factor: card.scaleFactor
                glyph: ""
                action: () => { if (card.player && card.player.canGoPrevious) card.player.previous(); }
            }
            Ctrl {
                factor: card.scaleFactor
                glyph: card.player && card.player.isPlaying ? "" : ""
                action: () => { if (card.player && card.player.canTogglePlaying) card.player.togglePlaying(); }
            }
            Ctrl {
                factor: card.scaleFactor
                glyph: ""
                action: () => { if (card.player && card.player.canGoNext) card.player.next(); }
            }
        }
    }
}

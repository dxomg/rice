// Desktop widget showing the current lyric line, pinned to the middle.
import QtQuick
import qs
import qs.Widgets

Item {
    id: root

    property var hostWindow: null

    width: 260
    height: 110

    readonly property real scaleFactor: Math.max(0.7, (width / 260 + height / 110) / 2)

    WidgetCard {
        id: card
        hostWindow: root.hostWindow
        widgetName: "lyrics"
        anchors.fill: parent

        function escapeHtml(text: string): string {
            return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        }

        // Blend two colours so the karaoke fill fades in between words
        // instead of flipping from dim to bright at each timestamp.
        function mixHex(a: color, b: color, t: real): string {
            const clamp = v => Math.min(1, Math.max(0, v));
            const hex = v => Math.round(clamp(v) * 255).toString(16).padStart(2, "0");
            return "#" + hex(a.r + (b.r - a.r) * t) + hex(a.g + (b.g - a.g) * t) + hex(a.b + (b.b - a.b) * t);
        }

        readonly property string lyricHtml: {
            const line = Lyrics.lines[Lyrics.currentIndex];
            if (!line)
                return "";
            const words = line.words || [];
            if (words.length === 0)
                return card.escapeHtml(line.text);

            const pos = Lyrics.position;
            let html = "";
            for (let i = 0; i < words.length; i++) {
                const start = words[i].time;
                const end = i + 1 < words.length ? words[i + 1].time : start + 0.6;
                const t = end > start ? Math.min(1, Math.max(0, (pos - start) / (end - start))) : (pos >= start ? 1 : 0);
                const color = card.mixHex(card.contentDim, card.contentText, t);
                html += '<span style="color:' + color + ';">' + card.escapeHtml(words[i].text) + "</span> ";
            }
            return html;
        }

        Item {
            id: lyricClip
            width: parent.width
            height: 3 * lineStep
            clip: true

            // Three full slots: the previous and next lines sit above and
            // below the active one, fully in view but softened.
            readonly property real lineStep: Math.max(18, (root.height - 12 * root.scaleFactor) / 3)

            // Fractional line position used to place the column. Animating
            // this (rather than the column's y) keeps the y binding intact
            // and makes line changes glide instead of jump.
            property real scrollPos: 0
            property real targetPos: 0

            // Line centres sit at (index + 0.5) * lineStep in the column, so
            // this offset puts line `scrollPos` in the middle of three slots.
            readonly property real columnY: (1 - scrollPos) * lineStep

            function updateScroll(snap: bool): void {
                const i = Lyrics.currentIndex;
                if (i < 0) {
                    glide.stop();
                    scrollPos = 0;
                    targetPos = 0;
                    return;
                }
                // New song or freshly fetched lyrics: jump straight there.
                if (snap || Math.abs(i - scrollPos) > 3) {
                    glide.stop();
                    scrollPos = i;
                    targetPos = i;
                    return;
                }
                // Position ticks ~4x/sec; don't restart the glide for them.
                if (i === targetPos)
                    return;
                targetPos = i;
                glide.to = i;
                glide.restart();
            }

            Column {
                id: lines
                width: parent.width
                y: lyricClip.columnY

                Repeater {
                    model: Lyrics.lines

                    delegate: Item {
                        width: parent.width
                        height: lyricClip.lineStep

                        // Zoom and fade with distance from the centre. The
                        // neighbours stay readable, just softer than the
                        // line currently being sung.
                        readonly property real distance: Math.abs(index - lyricClip.scrollPos)
                        opacity: Math.max(0.35, 1 - distance * 0.65)
                        scale: 1 - Math.min(distance, 1) * 0.08
                        transformOrigin: Item.Center

                        readonly property bool isCurrent: Lyrics.currentIndex === index
                        readonly property var line: Lyrics.lines[index]
                        readonly property bool wordMode: !!isCurrent && !!line && !!line.words && line.words.length > 0

                        Text {
                            anchors {
                                left: parent.left
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            text: wordMode ? card.lyricHtml : (line ? line.text || "♪" : "")
                            textFormat: wordMode ? Text.RichText : Text.PlainText
                            font.family: Theme.fontFamily
                            font.pixelSize: isCurrent ? 11 * root.scaleFactor : 9 * root.scaleFactor
                            font.bold: isCurrent
                            color: isCurrent ? card.contentText : card.contentDim
                            wrapMode: Text.WordWrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignHCenter
                            visible: text !== ""
                        }
                    }
                }
            }

            // Eased glide between lines. Only restarted when the line
            // actually changes, so position ticks don't interrupt it.
            NumberAnimation {
                id: glide
                target: lyricClip
                property: "scrollPos"
                duration: Motion.ms(420)
                easing.type: Easing.OutCubic
                running: false
            }

            Connections {
                target: Lyrics
                function onCurrentIndexChanged() { lyricClip.updateScroll(false); }
                function onLinesChanged() { lyricClip.updateScroll(true); }
            }

            Component.onCompleted: updateScroll(true)
        }
    }
}

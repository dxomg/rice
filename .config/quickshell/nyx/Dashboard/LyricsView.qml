import QtQuick
import "palette.js" as Palette
import qs

Item {
    id: root

    width: 296
    implicitHeight: 172

    function escapeHtml(text: string): string {
        return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    // Blend dim -> accent between word timestamps so the karaoke fill fades
    // rather than flipping at each word.
    function mixHex(a: color, b: color, t: real): string {
        const clamp = v => Math.min(1, Math.max(0, v));
        const hex = v => Math.round(clamp(v) * 255).toString(16).padStart(2, "0");
        return "#" + hex(a.r + (b.r - a.r) * t) + hex(a.g + (b.g - a.g) * t) + hex(a.b + (b.b - a.b) * t);
    }

    ListView {
        id: lyricsView
        anchors.fill: parent
        model: Lyrics.lines
        clip: true
        spacing: 4

        readonly property real delegateHeight: 30
        readonly property real lineStep: delegateHeight + spacing

        // Padding above and below lets the first and last lines sit in the
        // middle of the view just like every other line.
        readonly property real edgePad: Math.max(0, (height - delegateHeight) / 2)
        header: Item { width: lyricsView.width; height: lyricsView.edgePad }
        footer: Item { width: lyricsView.width; height: lyricsView.edgePad }

        // Fractional line position; contentY follows it through a binding so
        // the eased glide can't be broken by position ticks.
        property real scrollPos: 0
        property real targetPos: 0

        contentY: Math.min(Math.max(0, contentHeight - height), Math.max(0, scrollPos * lineStep))

        function updateScroll(snap: bool): void {
            const i = Lyrics.currentIndex;
            if (i < 0) {
                glide.stop();
                scrollPos = 0;
                targetPos = 0;
                return;
            }
            // New song or freshly fetched lyrics: jump straight there.
            if (snap || Math.abs(i - scrollPos) > 5) {
                glide.stop();
                scrollPos = i;
                targetPos = i;
                return;
            }
            // Position ticks ~10x/sec now; don't restart the glide for them.
            if (i === targetPos)
                return;
            targetPos = i;
            glide.to = i;
            glide.restart();
        }

        NumberAnimation {
            id: glide
            target: lyricsView
            property: "scrollPos"
            duration: Motion.ms(420)
            easing.type: Easing.OutCubic
            running: false
        }

        Connections {
            target: Lyrics
            function onCurrentIndexChanged() { lyricsView.updateScroll(false); }
            function onLinesChanged() { lyricsView.updateScroll(true); }
        }

        Component.onCompleted: updateScroll(true)

        delegate: Item {
            width: ListView.view.width
            height: lyricsView.delegateHeight
            required property int index
            readonly property var line: Lyrics.lines[index]
            readonly property bool isCurrent: Lyrics.currentIndex === index
            readonly property bool wordMode: !!isCurrent && !!line.words && line.words.length > 0

            // Neighbours stay fully in view, just softer and slightly smaller.
            readonly property real distance: Math.abs(index - lyricsView.scrollPos)
            opacity: Math.max(0.35, 1 - distance * 0.65)
            scale: 1 - Math.min(distance, 1) * 0.08
            transformOrigin: Item.Center

            readonly property string wordHtml: {
                if (!wordMode)
                    return "";
                let html = "";
                for (let i = 0; i < line.words.length; i++) {
                    const start = line.words[i].time;
                    const end = i + 1 < line.words.length ? line.words[i + 1].time : start + 0.6;
                    const t = end > start ? Math.min(1, Math.max(0, (Lyrics.position - start) / (end - start))) : (Lyrics.position >= start ? 1 : 0);
                    const color = root.mixHex(Palette.inkSoft, Theme.pink, t);
                    const size = (11 + 3 * t).toFixed(1);
                    const weight = t > 0.5 ? "bold" : "normal";
                    html += '<span style="color:' + color + ';font-size:' + size + 'px;font-weight:' + weight + ';">' + root.escapeHtml(line.words[i].text) + "</span> ";
                }
                return html;
            }

            Text {
                anchors.centerIn: parent
                width: parent.width - 12
                text: wordHtml
                textFormat: Text.RichText
                font.family: Theme.fontFamily
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                visible: wordMode
            }

            Text {
                anchors.centerIn: parent
                width: parent.width - 8
                text: line.text || "♪"
                font.family: Theme.fontFamily
                font.pixelSize: isCurrent ? 14 : 11
                font.bold: isCurrent
                color: isCurrent ? Theme.pink : Palette.inkSoft
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                visible: !wordMode
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: Lyrics.lines.length === 0
        text: Lyrics.player ? "No lyrics available" : "No media playing"
        font.family: Theme.fontFamily
        font.pixelSize: 10
        color: Palette.inkSoft
    }

    Text {
        anchors {
            top: parent.top
            right: parent.right
        }
        text: "TUI"
        font.family: Theme.fontFamily
        font.pixelSize: 8
        color: Palette.sapphire
        z: 2

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Ui.openLyricsTui()
        }
    }
}

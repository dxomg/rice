pragma Singleton

// Fetches synced lyrics for the current MPRIS track via the `lyrics` CLI.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    property var lines: []
    property int currentIndex: -1
    property string lastFetchKey: ""
    property real position: 0

    readonly property var player: {
        const all = Mpris.players.values;
        const playing = all.filter(p => p.isPlaying);
        return playing.length > 0 ? playing[0] : (all.length > 0 ? all[0] : null);
    }

    Process {
        id: fetchProc
        stdout: StdioCollector {
            onStreamFinished: {
                const parsed = root.parseLrc(text);
                root.lines = parsed;
                root.updateIndex();
            }
        }
    }

    function parseLrc(text: string): var {
        const result = [];
        for (const raw of text.split("\n")) {
            const match = raw.match(/^\[(\d{1,2}):(\d{2}(?:\.\d+)?)\]/);
            if (!match)
                continue;
            let body = raw.replace(/^\[[^\]]+\]/, "");
            body = body.replace(/\[end:[^\]]+\]/, "");

            const words = [];
            const pattern = /<(\d{1,2}):(\d{2}(?:\.\d+)?)>/g;
            let marker = pattern.exec(body);
            while (marker !== null) {
                const start = marker.index + marker[0].length;
                const next = pattern.exec(body);
                const end = next === null ? body.length : next.index;
                const word = body.slice(start, end).trim();
                if (word !== "") {
                    words.push({
                        text: word,
                        time: parseInt(marker[1], 10) * 60 + parseFloat(marker[2])
                    });
                }
                marker = next;
            }

            result.push({
                time: parseInt(match[1], 10) * 60 + parseFloat(match[2]),
                text: body.replace(/<[^>]+>/g, "").trim(),
                words: words
            });
        }
        return result;
    }

    Connections {
        target: root.player
        function onTrackChanged() { root.fetch(); }
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        // fetch() deduplicates by track identity, so this is cheap.
        onTriggered: root.fetch()
    }

    // Poll fast enough that the karaoke word fill fades smoothly instead of
    // stepping every quarter second. Scroll consumers guard against restarts.
    Timer {
        interval: 100
        running: root.player && root.player.isPlaying
        repeat: true
        onTriggered: {
            root.player.positionChanged();
            root.position = root.player.position;
            root.updateIndex();
        }
    }

    Component.onCompleted: root.fetch()

    function fetch(): void {
        const p = root.player;
        if (!p || !p.trackTitle) {
            root.lines = [];
            root.currentIndex = -1;
            root.lastFetchKey = "";
            return;
        }

        // The CLI needs the track length (and album, when available) to
        // resolve the right release. Without --duration it can pick a
        // different cached source, whose timestamps don't match the song.
        const duration = Math.round(p.length || 0);
        const key = [p.trackArtist || "", p.trackTitle, p.trackAlbum || "", duration].join("\u001f");
        if (key === root.lastFetchKey)
            return;
        root.lastFetchKey = key;

        const args = [
            "/home/dxomg/.local/bin/lyrics",
            "fetch",
            "--artist", p.trackArtist || "",
            "--title", p.trackTitle
        ];
        if (p.trackAlbum)
            args.push("--album", p.trackAlbum);
        if (duration > 0)
            args.push("--duration", String(duration));

        // Let the CLI pick the best provider; the extra metadata above is
        // what makes that choice reliable.
        fetchProc.exec(args);
    }

    readonly property bool available: root.lines.length > 0

    // How far through the active line we are, based on its word timestamps.
    // Returns 0 before the first word and 1 after the last, so callers can
    // scroll only while the line is actually being sung and hold in gaps.
    function lineProgress(index: int): real {
        if (index < 0 || index >= root.lines.length)
            return 0;
        const line = root.lines[index];
        if (!line)
            return 0;
        const words = line.words || [];
        const next = root.lines[index + 1];
        const start = words.length > 0 ? words[0].time : line.time;
        let end = words.length > 0 ? words[words.length - 1].time : (next ? next.time : 0);
        if (end <= start)
            end = next ? next.time : start + 0.001;
        return Math.min(1, Math.max(0, (root.position - start) / (end - start)));
    }

    IpcHandler {
        target: "lyrics"
        function count(): int { return root.lines.length; }
        function index(): int { return root.currentIndex; }
        function position(): real { return root.position; }
        function line(index: int): string {
            return index >= 0 && index < root.lines.length ? String(root.lines[index].text) : "out";
        }
        function status(): string {
            return root.player ? (root.player.trackArtist || "") + " / " + (root.player.trackTitle || "") : "no player";
        }
    }

    function updateIndex(): void {
        if (!root.player || root.lines.length === 0) {
            root.currentIndex = -1;
            return;
        }
        const pos = root.player.position;
        let idx = -1;
        for (let i = 0; i < root.lines.length; i++) {
            if (root.lines[i].time <= pos + 0.2)
                idx = i;
            else
                break;
        }
        root.currentIndex = idx;
    }
}

pragma Singleton

// State + persistence for draggable desktop widgets and modes.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string mode: "chill"
    property var enabled: ({ clock: true, stats: true, media: true, lyrics: false })
    property var positions: ({
        clock: [120, 120],
        stats: [320, 120],
        media: [120, 300],
        lyrics: [420, 300]
    })
    property var sizes: ({
        clock: [220, 110],
        stats: [220, 110],
        media: [260, 110],
        lyrics: [260, 110]
    })
    property var pinned: ({ clock: false, stats: false, media: false, lyrics: false })
    property var cardVisible: ({ clock: true, stats: true, media: true, lyrics: true })

    property string contextWidget: ""
    property int contextX: 0
    property int contextY: 0

    readonly property string configPath: Quickshell.statePath("widgets.conf")

    FileView {
        id: config
        path: root.configPath
        watchChanges: false

        onLoaded: root.load()
    }

    Component.onCompleted: {
        if (config.loaded)
            root.load();
    }

    function load(): void {
        const nextEnabled = ({ clock: true, stats: true, media: true, lyrics: false });
        const nextPositions = ({
            clock: [120, 120],
            stats: [320, 120],
            media: [120, 300],
            lyrics: [420, 300]
        });
        const nextSizes = ({
            clock: [220, 110],
            stats: [220, 110],
            media: [260, 110],
            lyrics: [260, 110]
        });
        const nextPinned = ({ clock: false, stats: false, media: false, lyrics: false });
        const nextCardVisible = ({ clock: true, stats: true, media: true, lyrics: true });
        let nextMode = "chill";

        for (const line of config.text().split("\n")) {
            if (line.startsWith("mode=")) {
                const value = line.slice(5).trim();
                if (["focus", "gaming", "chill"].indexOf(value) !== -1)
                    nextMode = value;
                continue;
            }
            const parts = line.split("=");
            if (parts.length !== 2)
                continue;
            const name = parts[0];
            const fields = parts[1].split(",");
            if (!(name in nextEnabled) || fields.length < 3)
                continue;
            nextEnabled[name] = fields[0] === "1";
            nextPositions[name] = [parseInt(fields[1], 10) || 0, parseInt(fields[2], 10) || 0];
            if (fields.length >= 5)
                nextSizes[name] = [parseInt(fields[3], 10) || 220, parseInt(fields[4], 10) || 110];
            if (fields.length >= 6)
                nextPinned[name] = fields[5] === "1";
            if (fields.length >= 7)
                nextCardVisible[name] = fields[6] === "1";
        }

        root.mode = nextMode;
        root.enabled = nextEnabled;
        root.positions = nextPositions;
        root.sizes = nextSizes;
        root.pinned = nextPinned;
        root.cardVisible = nextCardVisible;
    }

    function save(): void {
        if (!config.loaded)
            return;
        const lines = ["mode=" + root.mode];
        for (const name of ["clock", "stats", "media", "lyrics"]) {
            const pos = root.positions[name] || [0, 0];
            const size = root.sizes[name] || [220, 110];
            lines.push(name + "=" + (root.enabled[name] ? "1" : "0") + "," + pos[0] + "," + pos[1] + "," + size[0] + "," + size[1] + "," + (root.pinned[name] ? "1" : "0") + "," + (root.cardVisible[name] ? "1" : "0"));
        }
        config.setText(lines.join("\n") + "\n");
    }

    function visible(name: string): bool {
        if (root.mode === "gaming")
            return false;
        if (root.mode === "focus")
            return name === "clock";
        return !!root.enabled[name];
    }

    function resizeWidget(name: string, width: int, height: int, save: bool): void {
        const next = Object.assign({}, root.sizes);
        next[name] = [Math.max(160, width), Math.max(90, height)];
        root.sizes = next;
        if (save)
            root.save();
    }

    function resetWidget(name: string): void {
        const defaults = {
            clock: [120, 120, 220, 110],
            stats: [320, 120, 220, 110],
            media: [120, 300, 260, 110],
            lyrics: [420, 300, 260, 110]
        };
        const values = defaults[name];
        if (!values)
            return;
        const pos = Object.assign({}, root.positions);
        const size = Object.assign({}, root.sizes);
        pos[name] = [values[0], values[1]];
        size[name] = [values[2], values[3]];
        root.positions = pos;
        root.sizes = size;
        root.save();
    }

    function updateFromWM(name: string, x: int, y: int, width: int, height: int): void {
        if (!(name in root.positions))
            return;
        const pos = root.positions[name];
        const size = root.sizes[name] || [0, 0];
        if (pos[0] === x && pos[1] === y && size[0] === width && size[1] === height)
            return;
        const nextPos = Object.assign({}, root.positions);
        const nextSize = Object.assign({}, root.sizes);
        nextPos[name] = [x, y];
        nextSize[name] = [width, height];
        root.positions = nextPos;
        root.sizes = nextSize;
        root.save();
    }

    function openContext(name: string, x: int, y: int): void {
        root.contextWidget = name;
        root.contextX = x;
        root.contextY = y;
    }

    function closeContext(): void {
        root.contextWidget = "";
    }

    function toggleCard(name: string): void {
        if (!(name in root.cardVisible))
            return;
        const next = Object.assign({}, root.cardVisible);
        next[name] = !next[name];
        root.cardVisible = next;
        root.save();
    }

    function togglePin(name: string): void {
        if (!(name in root.pinned))
            return;
        const next = Object.assign({}, root.pinned);
        next[name] = !next[name];
        root.pinned = next;
        root.save();
    }

    function setMode(mode: string): void {
        if (["focus", "gaming", "chill"].indexOf(mode) === -1)
            return;
        root.mode = mode;
        root.save();
    }

    function toggleWidget(name: string): void {
        if (!(name in root.enabled))
            return;
        const next = Object.assign({}, root.enabled);
        next[name] = !next[name];
        root.enabled = next;
        root.save();
    }

    function moveWidget(name: string, x: int, y: int, save: bool): void {
        const next = Object.assign({}, root.positions);
        next[name] = [Math.max(0, x), Math.max(0, y)];
        root.positions = next;
        if (save)
            root.save();
    }

    IpcHandler {
        target: "widgets"
        function mode(): string { return root.mode; }
        function setMode(mode: string): void { root.setMode(mode); }
        function toggle(name: string): void { root.toggleWidget(name); }
        function pin(name: string): void { root.togglePin(name); }
        function card(name: string): void { root.toggleCard(name); }
        function menu(name: string, x: int, y: int): void { root.openContext(name, x, y); }
        function context(): string { return root.contextWidget; }
        function dismiss(): void { root.closeContext(); }
        function state(): string { return JSON.stringify(root.enabled); }
        function path(): string { return root.configPath; }
    }
}

pragma Singleton

// Tracks the real X11 pointer during a widget drag.
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root

    readonly property string script: Qt.resolvedUrl("scripts/pointer-track.py").toString().replace("file://", "")
    readonly property string pointerPath: Quickshell.statePath("pointer.txt")

    property bool active: false
    property string widgetName: ""
    property var origin: [0, 0]
    property int startX: 0
    property int startY: 0
    property bool firstSample: true

    FileView {
        id: pointerFile
        path: root.pointerPath
        watchChanges: true
        onFileChanged: this.reload()
        onLoaded: root.readPointer()
    }

    Process {
        id: tracker
        command: ["python3", root.script, root.pointerPath]
    }

    function readPointer(): void {
        const value = pointerFile.text().trim();
        if (value === "" || !root.active)
            return;
        if (value === "done") {
            root.finish();
            return;
        }
        const parts = value.split(/\s+/);
        if (parts.length !== 2)
            return;
        const px = parseInt(parts[0], 10);
        const py = parseInt(parts[1], 10);
        if (isNaN(px) || isNaN(py))
            return;
        if (root.firstSample) {
            root.startX = px;
            root.startY = py;
            root.firstSample = false;
            return;
        }
        const nx = root.origin[0] + px - root.startX;
        const ny = root.origin[1] + py - root.startY;
        WidgetState.moveWidget(root.widgetName, Math.max(0, nx), Math.max(0, ny), false);
    }

    function finish(): void {
        root.active = false;
        const pos = WidgetState.positions[root.widgetName] || [0, 0];
        const grid = 20;
        WidgetState.moveWidget(
            root.widgetName,
            Math.round(pos[0] / grid) * grid,
            Math.round(pos[1] / grid) * grid,
            true
        );
    }

    function start(name: string, x: int, y: int): void {
        root.widgetName = name;
        root.origin = [x, y];
        root.firstSample = true;
        root.active = true;
        tracker.exec(["python3", root.script, root.pointerPath]);
    }
}

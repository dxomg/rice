pragma Singleton

// Wallpaper helpers for per-widget contrast sampling.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string fehbgPath: Quickshell.env("HOME") + "/.fehbg"
    property string imagePath: ""
    readonly property string wallpaperFile: root.imagePath.replace("file://", "")

    // A small cached copy of the wallpaper. Color sampling uses this instead of
    // the full-resolution image, which can be 30+ MB decoded per load.
    readonly property string thumbPath: Quickshell.statePath("wallpaper-thumb.png")
    property string quantizerSource: ""

    property int imageWidth: 1920
    property int imageHeight: 1080
    property int pendingWidth: 0
    property int pendingHeight: 0

    FileView {
        id: fehbg
        path: root.fehbgPath
        watchChanges: true
        onLoaded: root.parse()
        onFileChanged: this.reload()
    }

    Process {
        id: thumbnail
        command: [
            "python3", "-c",
            "from PIL import Image; import sys; im = Image.open(sys.argv[1]).convert('RGB'); im.thumbnail((160, 90)); im.save(sys.argv[2]); print(im.size[0], im.size[1])",
            root.wallpaperFile, root.thumbPath
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/);
                if (parts.length === 2) {
                    root.pendingWidth = parseInt(parts[0], 10) || 160;
                    root.pendingHeight = parseInt(parts[1], 10) || 90;
                }
            }
        }
        onExited: exitCode => {
            if (exitCode !== 0 || root.pendingWidth === 0)
                return;
            root.imageWidth = root.pendingWidth;
            root.imageHeight = root.pendingHeight;
            root.quantizerSource = "file://" + root.thumbPath;
        }
    }

    Component.onCompleted: {
        if (fehbg.loaded)
            root.parse();
    }

    function parse(): void {
        const match = fehbg.text().match(/'([^']+)'/);
        root.imagePath = match ? "file://" + match[1] : "";
        if (root.wallpaperFile !== "")
            thumbnail.running = true;
    }

    // Map a screen-relative rectangle into wallpaper pixels (feh --bg-fill).
    function contrastRect(x: int, y: int, w: int, h: int): rect {
        const screen = Quickshell.screens[0];
        const sw = screen ? screen.width : 1600;
        const sh = screen ? screen.height : 900;
        const scale = Math.max(sw / root.imageWidth, sh / root.imageHeight);
        const ox = (sw - root.imageWidth * scale) / 2;
        const oy = (sh - root.imageHeight * scale) / 2;

        const ix = Math.max(0, Math.min(root.imageWidth - 1, (x - ox) / scale));
        const iy = Math.max(0, Math.min(root.imageHeight - 1, (y - oy) / scale));
        const iw = Math.max(1, Math.min(root.imageWidth - ix, w / scale));
        const ih = Math.max(1, Math.min(root.imageHeight - iy, h / scale));
        return Qt.rect(ix, iy, iw, ih);
    }
}

pragma Singleton

// Maps each active i3 workspace to a glyph for the app currently on it.
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io

Singleton {
    id: root

    property var icons: ({})

    Process {
        id: treeProc
        command: ["i3-msg", "-t", "get_tree"]

        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                try {
                    const data = JSON.parse(text);

                    function walk(node) {
                        if (node.type === "workspace" && typeof node.num === "number") {
                            const classes = [];
                            function collect(n) {
                                if (n.window_properties && n.window_properties.class)
                                    classes.push(String(n.window_properties.class).toLowerCase());
                                (n.nodes || []).forEach(collect);
                                (n.floating_nodes || []).forEach(collect);
                            }
                            collect(node);

                            let glyph = "";
                            for (const cls of classes) {
                                const candidate = root.iconFor(cls);
                                if (candidate !== "") {
                                    glyph = candidate;
                                    break;
                                }
                            }
                            map[node.num] = glyph || (classes.length > 0 ? "" : "");
                            return;
                        }
                        (node.nodes || []).forEach(walk);
                        (node.floating_nodes || []).forEach(walk);
                    }
                    walk(data);
                } catch (e) {}
                root.icons = map;
            }
        }
    }

    Connections {
        target: I3
        function onRawEvent() {
            if (!treeProc.running)
                treeProc.running = true;
        }
    }

    Component.onCompleted: treeProc.running = true

    function iconFor(cls: string): string {
        if (cls.indexOf("firefox") !== -1) return "";
        if (cls.indexOf("chrom") !== -1) return "";
        if (cls.indexOf("thunderbird") !== -1) return "";
        if (cls.indexOf("alacritty") !== -1 || cls.indexOf("term") !== -1 || cls.indexOf("konsole") !== -1) return "";
        if (cls.indexOf("discord") !== -1 || cls.indexOf("vesktop") !== -1) return "";
        if (cls.indexOf("spotify") !== -1) return "";
        if (cls.indexOf("code") !== -1 || cls.indexOf("cursor") !== -1) return "";
        if (cls.indexOf("qbittorrent") !== -1) return "";
        if (cls.indexOf("obs") !== -1) return "";
        if (cls.indexOf("dolphin") !== -1 || cls.indexOf("nautilus") !== -1 || cls.indexOf("thunar") !== -1) return "";
        if (cls.indexOf("gimp") !== -1) return "";
        if (cls.indexOf("mpv") !== -1 || cls.indexOf("vlc") !== -1) return "";
        if (cls.indexOf("steam") !== -1) return "";
        if (cls.indexOf("libreoffice") !== -1) return "";
        return "";
    }
}

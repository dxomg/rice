// nyx - Quickshell desktop shell
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Bar
import qs.Launcher
import qs.Lock

Scope {
    Process {
        id: lowerWidgets
        command: [
            "python3",
            Qt.resolvedUrl("scripts/lower-widgets.py").toString().replace("file://", ""),
            Quickshell.statePath("widgets.conf")
        ]
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        onTriggered: {
            if (!lowerWidgets.running)
                lowerWidgets.running = true;
        }
    }

    Bar {}
    Launcher {}
    Lock {}
}

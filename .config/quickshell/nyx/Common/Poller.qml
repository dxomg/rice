// Reusable "run a command, keep its last stdout line" helper.
// One instance per data source, all living in a single Quickshell process.
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property list<string> command: []
    property int interval: 1000
    property string output: ""
    property bool active: true

    Process {
        id: proc
        command: root.command

        stdout: StdioCollector {
            onStreamFinished: root.output = text.trim()
        }
    }

    Timer {
        running: root.active && root.interval > 0 && root.command.length > 0
        interval: root.interval
        repeat: true
        onTriggered: {
            if (!proc.running)
                proc.running = true;
        }
    }

    Component.onCompleted: {
        if (root.command.length > 0)
            proc.running = true;
    }
}

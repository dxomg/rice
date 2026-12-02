pragma Singleton

// System data for the bar. All sources live here (not per-widget) so there
// is only one process behind each metric.
import Quickshell
import QtQuick
import qs.Common

Singleton {
    id: root

    readonly property string script: Qt.resolvedUrl("scripts/stats.sh").toString().replace("file://", "")

    readonly property string cpu: cpuPoll.output
    readonly property string gpu: gpuPoll.output
    readonly property string memory: memPoll.output
    readonly property string volume: volPoll.output
    readonly property string battery: batPoll.output

    readonly property string clockText: Qt.formatDateTime(clock.date, "ddd dd MMM  hh:mm AP")
    readonly property string clockDate: Qt.formatDateTime(clock.date, "ddd dd MMM")
    readonly property string clockTime: Qt.formatDateTime(clock.date, "hh:mm AP")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Poller { id: cpuPoll; command: ["sh", root.script, "cpu"]; interval: 2000 }
    Poller { id: gpuPoll; command: ["sh", root.script, "gpu"]; interval: 2000 }
    Poller { id: memPoll; command: ["sh", root.script, "mem"]; interval: 5000 }
    Poller { id: volPoll; command: ["sh", root.script, "vol"]; interval: 1000 }
    Poller { id: batPoll; command: ["sh", root.script, "bat"]; interval: 30000 }
}

pragma Singleton

// Local system data for the dashboard card.
import QtQuick
import Quickshell
import qs.Common

Singleton {
    id: root

    readonly property string script: Qt.resolvedUrl("../scripts/dashboard.sh").toString().replace("file://", "")
    readonly property string distro: distroPoll.output || "Linux"
    readonly property string uptime: uptimePoll.output || "just now"
    readonly property int cpu: parseInt(cpuPoll.output, 10) || 0
    readonly property int mem: parseInt(memPoll.output, 10) || 0
    readonly property int gpu: parseInt(gpuPoll.output, 10) || 0

    Poller { id: distroPoll; command: ["sh", root.script, "distro"]; interval: 60000 }
    Poller { id: uptimePoll; command: ["sh", root.script, "uptime"]; interval: 30000 }
    Poller { id: cpuPoll; command: ["sh", root.script, "cpu"]; interval: 3000 }
    Poller { id: memPoll; command: ["sh", root.script, "mem"]; interval: 5000 }
    Poller { id: gpuPoll; command: ["sh", root.script, "gpu"]; interval: 3000 }
}

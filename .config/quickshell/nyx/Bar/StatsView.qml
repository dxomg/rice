// Right island: Wi-Fi / Bluetooth / audio status. Click to open controls.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs
import qs.Bar
import qs.Common

Island {
    id: stats

    required property var screenObj
    clicked: () => Ui.togglePanelFor(stats.screenObj)

    readonly property string script: Qt.resolvedUrl("../scripts/panel.sh").toString().replace("file://", "")

    readonly property bool wifiOn: wifiStatePoll.output === "enabled"
    readonly property bool bluetoothOn: btStatePoll.output === "on"

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: stats.sink && stats.sink.audio && typeof stats.sink.audio.volume === "number" ? stats.sink.audio.volume : 0
    readonly property bool muted: stats.sink && stats.sink.audio && typeof stats.sink.audio.muted === "boolean" ? stats.sink.audio.muted : false

    Poller { id: wifiStatePoll; command: ["sh", stats.script, "wifi-state"]; interval: 5000 }
    Poller { id: btStatePoll; command: ["sh", stats.script, "bt-state"]; interval: 5000 }

    PwObjectTracker { objects: [stats.sink] }

    rowData: [
    Row {
        spacing: 12

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: ""
            font.family: Theme.fontFamily
            font.pixelSize: 11
            color: stats.wifiOn ? Theme.green : Theme.overlay
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "󰂯"
            font.family: Theme.fontFamily
            font.pixelSize: 11
            color: stats.bluetoothOn ? Theme.mauve : Theme.overlay
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: stats.muted ? "" : ""
            font.family: Theme.fontFamily
            font.pixelSize: 11
            color: stats.muted ? Theme.red : Theme.sapphire
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: stats.muted ? "Mute" : Math.round(stats.volume * 100) + "%"
            font.family: Theme.fontFamily
            font.pixelSize: 9
            color: stats.muted ? Theme.red : Theme.text
        }
    }
    ]
}

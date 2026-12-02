// Control-centre contents: media, volume, quick toggles, tray.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Networking
import Quickshell.Bluetooth
import qs
import qs.Bar
import qs.Common

Item {
    id: root

    width: 360
    implicitHeight: column.implicitHeight + 24

    readonly property string script: Qt.resolvedUrl("../scripts/panel.sh").toString().replace("file://", "")

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: root.sink && root.sink.audio && typeof root.sink.audio.volume === "number" ? root.sink.audio.volume : 0
    readonly property bool muted: root.sink && root.sink.audio && typeof root.sink.audio.muted === "boolean" ? root.sink.audio.muted : false

    readonly property var audioNodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var outputDevices: root.audioNodes.filter(n => !n.isStream && n.isSink)
    readonly property var inputDevices: root.audioNodes.filter(n => !n.isStream && !n.isSink)
    readonly property var streams: root.audioNodes.filter(n => n.isStream)

    readonly property string outputName: {
        const n = Pipewire.defaultAudioSink;
        return n ? (n.description || n.name || "Output") : "Output";
    }
    readonly property string inputName: {
        const n = Pipewire.defaultAudioSource;
        return n ? (n.description || n.name || "Input") : "Input";
    }
    readonly property bool inputMuted: {
        const n = Pipewire.defaultAudioSource;
        return n && n.audio && typeof n.audio.muted === "boolean" ? n.audio.muted : false;
    }

    function cycleOutput(delta: int): void {
        const list = root.outputDevices;
        if (list.length === 0)
            return;
        const idx = Math.max(0, list.indexOf(Pipewire.defaultAudioSink));
        Pipewire.preferredDefaultAudioSink = list[(idx + delta + list.length) % list.length];
    }

    function cycleInput(delta: int): void {
        const list = root.inputDevices;
        if (list.length === 0)
            return;
        const idx = Math.max(0, list.indexOf(Pipewire.defaultAudioSource));
        Pipewire.preferredDefaultAudioSource = list[(idx + delta + list.length) % list.length];
    }

    readonly property var wifiDevice: {
        const list = Networking.devices.values;
        for (const device of list) {
            if (device.type === DeviceType.Wifi)
                return device;
        }
        return null;
    }

    readonly property var bluetoothAdapter: Bluetooth.defaultAdapter
    property var pendingNetwork: null
    property string networkPassword: ""
    property string openSection: ""

    EnterAnimation {
        id: enter
        target: root
        duration: 200
        fromScale: 0.98
    }
    function playEnter(): void { enter.play() }
    Component.onCompleted: enter.play()

    readonly property bool showWifi: root.openSection === "wifi"
    readonly property bool showBluetooth: root.openSection === "bluetooth"
    readonly property bool showWallpapers: root.openSection === "wallpapers"
    readonly property bool showWidgets: root.openSection === "widgets"

    function toggleSection(name: string): void {
        root.openSection = root.openSection === name ? "" : name;
    }

    Timer {
        id: btScanTimer
        interval: 10000
        onTriggered: {
            if (root.bluetoothAdapter)
                root.bluetoothAdapter.discovering = false;
        }
    }

    function scanBluetooth(): void {
        if (!root.bluetoothAdapter)
            return;
        root.bluetoothAdapter.enabled = true;
        root.bluetoothAdapter.discovering = true;
        btScanTimer.restart();
    }

    function activateNetwork(network): void {
        if (!network)
            return;
        if (network.connected) {
            network.disconnect();
            return;
        }
        if (network.known) {
            network.connect();
            return;
        }
        root.pendingNetwork = network;
        root.networkPassword = "";
    }

    function connectPending(): void {
        if (!root.pendingNetwork)
            return;
        if (root.networkPassword !== "")
            root.pendingNetwork.connectWithPsk(root.networkPassword);
        else
            root.pendingNetwork.connect();
        root.pendingNetwork = null;
        root.networkPassword = "";
    }

    function activateDevice(device): void {
        if (!device)
            return;
        if (device.connected)
            device.disconnect();
        else if (device.paired)
            device.connect();
        else
            device.pair();
    }

    PwObjectTracker { objects: root.audioNodes }

    Poller { id: wifiPoll; command: ["sh", root.script, "wifi-state"]; interval: 5000 }
    Poller { id: btPoll; command: ["sh", root.script, "bt-state"]; interval: 5000 }

    Process { id: actionProc }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: "#F01e1e2e"
        border.width: 1
        border.color: Theme.islandBorder
    }

    Column {
        id: column
        anchors {
            fill: parent
            margins: 12
        }
        spacing: 12

        // ---- header ----
        Item {
            width: parent.width
            height: 18
            Text {
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }
                text: "Quick Settings"
                font.family: Theme.fontFamily
                font.pixelSize: 11
                font.bold: true
                color: Theme.pink
            }
            Rectangle {
                anchors {
                    right: parent.right
                    rightMargin: 172
                    verticalCenter: parent.verticalCenter
                }
                width: 66
                height: 18
                radius: 6
                color: root.showWidgets ? "#f5c2e7" : "transparent"
                border.width: 1
                border.color: root.showWidgets ? Theme.pink : Theme.overlay

                Text {
                    anchors.centerIn: parent
                    text: "Widgets"
                    font.family: Theme.fontFamily
                    font.pixelSize: 8
                    color: root.showWidgets ? Theme.base : Theme.overlay
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleSection("widgets")
                }
            }
            Rectangle {
                anchors {
                    right: parent.right
                    rightMargin: 88
                    verticalCenter: parent.verticalCenter
                }
                width: 82
                height: 18
                radius: 6
                color: root.showWallpapers ? "#f5c2e7" : "transparent"
                border.width: 1
                border.color: root.showWallpapers ? Theme.pink : Theme.overlay

                Text {
                    anchors.centerIn: parent
                    text: "▧ Wallpaper"
                    font.family: Theme.fontFamily
                    font.pixelSize: 8
                    color: root.showWallpapers ? Theme.base : Theme.overlay
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleSection("wallpapers")
                }
            }
            Rectangle {
                anchors {
                    right: parent.right
                    rightMargin: 18
                    verticalCenter: parent.verticalCenter
                }
                width: 58
                height: 18
                radius: 6
                color: Motion.enabled ? "#f5c2e7" : "transparent"
                border.width: 1
                border.color: Motion.enabled ? Theme.pink : Theme.overlay

                Behavior on color {
                    ColorAnimation { duration: Motion.ms(140) }
                }
                Behavior on border.color {
                    ColorAnimation { duration: Motion.ms(140) }
                }

                Text {
                    anchors.centerIn: parent
                    text: "Anim"
                    font.family: Theme.fontFamily
                    font.pixelSize: 8
                    color: Motion.enabled ? Theme.base : Theme.overlay
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Motion.toggle()
                }
            }
            Text {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                text: "✕"
                font.family: Theme.fontFamily
                font.pixelSize: 11
                color: Theme.overlay
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Ui.setPanel(false)
                }
            }
        }

        // ---- volume ----
        Row {
            width: parent.width
            spacing: 8

            Text {
                width: 16
                anchors.verticalCenter: parent.verticalCenter
                text: root.muted ? "" : ""
                font.family: Theme.fontFamily
                font.pixelSize: 12
                color: Theme.sapphire
            }

            Slider {
                width: parent.width - 16 - 8 - 38
                anchors.verticalCenter: parent.verticalCenter
                value: root.volume
                activeColor: Theme.mauve
                setValue: v => {
                    if (root.sink && root.sink.audio && typeof root.sink.audio.volume === "number") {
                        root.sink.audio.volume = v;
                        root.sink.audio.muted = false;
                        Notify.showOsd("", Math.round(v * 100) + "%");
                    }
                }
            }

            Text {
                width: 38
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(root.volume * 100) + "%"
                font.family: Theme.fontFamily
                font.pixelSize: 9
                color: Theme.pink
                horizontalAlignment: Text.AlignRight
            }
        }

        // ---- audio management ----
        Rectangle {
            width: parent.width
            height: audioInner.implicitHeight + 20
            radius: 10
            color: Theme.base
            border.width: 1
            border.color: Theme.islandBorder

            Column {
                id: audioInner
                anchors {
                    fill: parent
                    margins: 10
                }
                spacing: 8

                Text {
                    text: "Audio"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.pink
                }

                Item {
                    width: parent.width
                    height: 20
                    Text {
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                        text: ""
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        color: Theme.sapphire
                    }
                    Text {
                        anchors {
                            left: parent.left
                            leftMargin: 22
                            right: parent.right
                            rightMargin: 46
                            verticalCenter: parent.verticalCenter
                        }
                        text: root.outputName
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        color: Theme.text
                        elide: Text.ElideRight
                    }
                    Text {
                        anchors {
                            right: parent.right
                            rightMargin: 26
                            verticalCenter: parent.verticalCenter
                        }
                        text: "‹"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        color: Theme.overlay
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.cycleOutput(-1)
                        }
                    }
                    Text {
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        text: "›"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        color: Theme.overlay
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.cycleOutput(1)
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: 20
                    Text {
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                        text: ""
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        color: Theme.mauve
                    }
                    Text {
                        anchors {
                            left: parent.left
                            leftMargin: 22
                            right: parent.right
                            rightMargin: 90
                            verticalCenter: parent.verticalCenter
                        }
                        text: root.inputName
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        color: Theme.text
                        elide: Text.ElideRight
                    }
                    Text {
                        anchors {
                            right: parent.right
                            rightMargin: 66
                            verticalCenter: parent.verticalCenter
                        }
                        text: "‹"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        color: Theme.overlay
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.cycleInput(-1)
                        }
                    }
                    Text {
                        anchors {
                            right: parent.right
                            rightMargin: 46
                            verticalCenter: parent.verticalCenter
                        }
                        text: "›"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        color: Theme.overlay
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.cycleInput(1)
                        }
                    }
                    Switch {
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        checked: !root.inputMuted
                        onToggle: () => {
                            const n = Pipewire.defaultAudioSource;
                            if (n && n.audio)
                                n.audio.muted = !n.audio.muted;
                        }
                    }
                }

                ListView {
                    width: parent.width
                    height: Math.min(120, count * 30)
                    clip: true
                    visible: count > 0
                    model: ScriptModel { values: root.streams }

                    delegate: Item {
                        width: ListView.view.width
                        height: 30
                        required property var modelData
                        readonly property real appVolume: modelData.audio && typeof modelData.audio.volume === "number" ? modelData.audio.volume : 0

                        Text {
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                            }
                            width: 90
                            text: {
                                const props = modelData.properties || {};
                                return props["application.name"] || modelData.description || modelData.name;
                            }
                            font.family: Theme.fontFamily
                            font.pixelSize: 8
                            color: Theme.overlay
                            elide: Text.ElideRight
                        }

                        Slider {
                            anchors {
                                left: parent.left
                                leftMargin: 96
                                right: parent.right
                                rightMargin: 34
                                verticalCenter: parent.verticalCenter
                            }
                            value: appVolume
                            setValue: v => {
                                if (modelData.audio)
                                    modelData.audio.volume = v;
                            }
                        }

                        Text {
                            anchors {
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            width: 30
                            text: Math.round(appVolume * 100) + "%"
                            font.family: Theme.fontFamily
                            font.pixelSize: 8
                            color: Theme.pink
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }
            }
        }

        // ---- quick toggles ----
        Row {
            width: parent.width
            spacing: 8

            Toggle {
                glyph: ""
                label: "Wi-Fi"
                active: root.showWifi
                action: () => { root.toggleSection("wifi"); }
            }

            Toggle {
                glyph: "󰂯"
                label: "Bluetooth"
                active: root.showBluetooth
                action: () => { root.toggleSection("bluetooth"); }
            }

            Toggle {
                glyph: ""
                label: "Mute"
                active: root.muted
                action: () => {
                    if (root.sink && root.sink.audio)
                        root.sink.audio.muted = !root.sink.audio.muted;
                }
            }
        }

        // ---- wifi ----
        Rectangle {
            visible: root.showWifi
            opacity: visible ? 1 : 0
            width: parent.width
            height: wifiInner.implicitHeight + 20
            radius: 10
            color: Theme.base
            border.width: 1
            border.color: Theme.islandBorder

            Behavior on opacity {
                NumberAnimation { duration: Motion.ms(160); easing.type: Easing.OutQuad }
            }

            Column {
                id: wifiInner
                anchors {
                    fill: parent
                    margins: 10
                }
                spacing: 6

                Item {
                    width: parent.width
                    height: 18
                    Text {
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                        text: "  Wi-Fi"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        color: Theme.sapphire
                    }
                    Button {
                        anchors {
                            right: parent.right
                            rightMargin: 38
                            verticalCenter: parent.verticalCenter
                        }
                        label: "Scan"
                        action: () => actionProc.exec(["nmcli", "device", "wifi", "rescan"])
                    }
                    Switch {
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        checked: Networking.wifiEnabled
                        onToggle: () => { Networking.wifiEnabled = !Networking.wifiEnabled; }
                    }
                }

                ListView {
                    width: parent.width
                    height: 150
                    clip: true
                    model: ScriptModel {
                        values: root.wifiDevice ? [...root.wifiDevice.networks.values].sort((a, b) =>
                            (b.connected - a.connected) || (b.signalStrength - a.signalStrength)) : []
                    }

                    delegate: Item {
                        width: ListView.view.width
                        height: 30
                        required property var modelData

                        Text {
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                            }
                            text: ""
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            color: modelData.connected ? Theme.green : Theme.overlay
                        }
                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: 24
                                verticalCenter: parent.verticalCenter
                            }
                            width: parent.width - 52
                            text: modelData.name
                            font.family: Theme.fontFamily
                            font.pixelSize: 9
                            color: modelData.connected ? Theme.text : Theme.overlay
                            elide: Text.ElideRight
                        }
                        Text {
                            anchors {
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            text: modelData.connected ? "✓" : (modelData.known ? "•" : "")
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            color: Theme.sapphire
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.activateNetwork(modelData)
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: "No networks found"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    color: Theme.overlay
                    visible: !root.wifiDevice || root.wifiDevice.networks.count === 0
                }

                Row {
                    visible: root.pendingNetwork !== null
                    spacing: 6

                    TextInput {
                        id: pskInput
                        width: 220
                        echoMode: TextInput.Password
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        color: Theme.text
                        selectionColor: Theme.mauve

                        onVisibleChanged: {
                            if (visible) {
                                text = "";
                                root.networkPassword = "";
                                forceActiveFocus();
                            }
                        }
                        onTextChanged: root.networkPassword = text
                        onAccepted: root.connectPending()
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Connect"
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        color: Theme.pink

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.connectPending()
                        }
                    }
                }
            }
        }

        // ---- bluetooth ----
        Rectangle {
            visible: root.showBluetooth
            opacity: visible ? 1 : 0
            width: parent.width
            height: btInner.implicitHeight + 20
            radius: 10
            color: Theme.base
            border.width: 1
            border.color: Theme.islandBorder

            Behavior on opacity {
                NumberAnimation { duration: Motion.ms(160); easing.type: Easing.OutQuad }
            }

            Column {
                id: btInner
                anchors {
                    fill: parent
                    margins: 10
                }
                spacing: 6

                Item {
                    width: parent.width
                    height: 18
                    Text {
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                        text: "󰂯  Bluetooth"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        color: Theme.mauve
                    }
                    Button {
                        anchors {
                            right: parent.right
                            rightMargin: 38
                            verticalCenter: parent.verticalCenter
                        }
                        label: root.bluetoothAdapter && root.bluetoothAdapter.discovering ? "…" : "Scan"
                        action: () => root.scanBluetooth()
                    }
                    Switch {
                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        checked: root.bluetoothAdapter ? root.bluetoothAdapter.enabled : false
                        onToggle: () => {
                            if (root.bluetoothAdapter)
                                root.bluetoothAdapter.enabled = !root.bluetoothAdapter.enabled;
                        }
                    }
                }

                ListView {
                    width: parent.width
                    height: 150
                    clip: true
                    model: Bluetooth.devices

                    delegate: Item {
                        width: ListView.view.width
                        height: 30
                        required property var modelData

                        Image {
                            id: deviceIcon
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                            }
                            source: Quickshell.iconPath(modelData.icon || "", true)
                            width: 16
                            height: 16
                            fillMode: Image.PreserveAspectFit
                            visible: source !== ""
                        }
                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: 22
                                verticalCenter: parent.verticalCenter
                            }
                            width: parent.width - 50
                            text: modelData.name || modelData.deviceName || modelData.address
                            font.family: Theme.fontFamily
                            font.pixelSize: 9
                            color: modelData.connected ? Theme.text : Theme.overlay
                            elide: Text.ElideRight
                        }
                        Text {
                            anchors {
                                right: parent.right
                                verticalCenter: parent.verticalCenter
                            }
                            text: modelData.connected ? "✓" : (modelData.paired ? "•" : "")
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            color: Theme.mauve
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.activateDevice(modelData)
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: "No Bluetooth devices"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    color: Theme.overlay
                    visible: Bluetooth.devices.count === 0
                }
            }
        }

        // ---- widgets + modes ----
        Rectangle {
            visible: root.showWidgets
            opacity: visible ? 1 : 0
            width: parent.width
            height: widgetInner.implicitHeight + 20
            radius: 10
            color: Theme.base
            border.width: 1
            border.color: Theme.islandBorder

            Behavior on opacity {
                NumberAnimation { duration: Motion.ms(160); easing.type: Easing.OutQuad }
            }

            Column {
                id: widgetInner
                anchors {
                    fill: parent
                    margins: 10
                }
                spacing: 8

                Text {
                    text: "Widgets"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.pink
                }

                Row {
                    spacing: 6
                    Button {
                        label: "Clock"
                        active: !!WidgetState.enabled.clock
                        action: () => WidgetState.toggleWidget("clock")
                    }
                    Button {
                        label: "Stats"
                        active: !!WidgetState.enabled.stats
                        action: () => WidgetState.toggleWidget("stats")
                    }
                    Button {
                        label: "Media"
                        active: !!WidgetState.enabled.media
                        action: () => WidgetState.toggleWidget("media")
                    }
                    Button {
                        label: "Lyrics"
                        active: !!WidgetState.enabled.lyrics
                        action: () => WidgetState.toggleWidget("lyrics")
                    }
                }

                Text {
                    text: "Frame"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    color: Theme.overlay
                }

                Row {
                    spacing: 6
                    Button {
                        label: "C"
                        active: !!WidgetState.cardVisible.clock
                        action: () => WidgetState.toggleCard("clock")
                    }
                    Button {
                        label: "S"
                        active: !!WidgetState.cardVisible.stats
                        action: () => WidgetState.toggleCard("stats")
                    }
                    Button {
                        label: "M"
                        active: !!WidgetState.cardVisible.media
                        action: () => WidgetState.toggleCard("media")
                    }
                    Button {
                        label: "L"
                        active: !!WidgetState.cardVisible.lyrics
                        action: () => WidgetState.toggleCard("lyrics")
                    }
                }

                Text {
                    text: "Pin"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    color: Theme.overlay
                }

                Row {
                    spacing: 6
                    Button {
                        label: "C"
                        active: !!WidgetState.pinned.clock
                        action: () => WidgetState.togglePin("clock")
                    }
                    Button {
                        label: "S"
                        active: !!WidgetState.pinned.stats
                        action: () => WidgetState.togglePin("stats")
                    }
                    Button {
                        label: "M"
                        active: !!WidgetState.pinned.media
                        action: () => WidgetState.togglePin("media")
                    }
                    Button {
                        label: "L"
                        active: !!WidgetState.pinned.lyrics
                        action: () => WidgetState.togglePin("lyrics")
                    }
                }

                Text {
                    text: "Mode"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    color: Theme.overlay
                }

                Row {
                    spacing: 6
                    Button {
                        label: "Focus"
                        active: WidgetState.mode === "focus"
                        action: () => WidgetState.setMode("focus")
                    }
                    Button {
                        label: "Gaming"
                        active: WidgetState.mode === "gaming"
                        action: () => WidgetState.setMode("gaming")
                    }
                    Button {
                        label: "Chill"
                        active: WidgetState.mode === "chill"
                        action: () => WidgetState.setMode("chill")
                    }
                }
            }
        }

        // ---- wallpaper picker ----
        Rectangle {
            visible: root.showWallpapers
            opacity: visible ? 1 : 0
            width: parent.width
            height: pickerLoader.implicitHeight + 20
            radius: 10
            color: Theme.base
            border.width: 1
            border.color: Theme.islandBorder

            Behavior on opacity {
                NumberAnimation { duration: Motion.ms(160); easing.type: Easing.OutQuad }
            }

            // Only build the thumbnail grid when the picker is actually opened;
            // otherwise Qt decodes wallpapers even while the panel is hidden.
            Loader {
                id: pickerLoader
                active: root.showWallpapers
                anchors {
                    fill: parent
                    margins: 10
                }
                sourceComponent: Component {
                    WallpaperPicker {}
                }
            }
        }

        // ---- tray ----
        Rectangle {
            width: parent.width
            height: 34
            radius: 8
            color: Theme.base

            Tray {
                anchors {
                    left: parent.left
                    leftMargin: 10
                    verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}

// Pastel tabbed dashboard, opened from the clock in the centre island.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "palette.js" as Palette
import qs
import qs.Common

Item {
    id: root

    width: 640
    height: 390

    EnterAnimation {
        id: enter
        target: root
        duration: 200
        fromScale: 0.98
    }
    function playEnter(): void { enter.play() }
    Component.onCompleted: enter.play()

    Connections {
        target: Ui
        function onDashboardOpenChanged() {
            if (Ui.dashboardOpen)
                Ui.setLyrics(Lyrics.available);
        }
    }

    Connections {
        target: Lyrics
        function onAvailableChanged() {
            if (Ui.dashboardOpen)
                Ui.setLyrics(Lyrics.available);
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Palette.cream
        border.width: 1
        border.color: Palette.border
    }

    Column {
        anchors {
            fill: parent
            margins: 12
        }
        spacing: 8

        Item {
            width: parent.width
            height: 34

            Row {
                anchors.left: parent.left
                spacing: 2
                Tab {
                    glyph: "▦"
                    label: "Dashboard"
                    active: Ui.dashboardTab === 0
                    action: () => Ui.setDashboardTab(0)
                }
                Tab {
                    glyph: ""
                    label: "Status"
                    active: Ui.dashboardTab === 1
                    action: () => Ui.setDashboardTab(1)
                }
            }

            Text {
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                text: "✕"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                color: Palette.inkSoft

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Ui.setDashboard(false)
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Palette.border
        }

        Loader {
            id: tabLoader
            width: parent.width
            height: parent.height - 51
            sourceComponent: Ui.dashboardTab === 0 ? dashboardTab : statusTab
            onLoaded: tabEnter.play()
        }

        EnterAnimation {
            id: tabEnter
            target: tabLoader.item
            duration: 160
            fromScale: 1
        }
    }

    // ---------------- Dashboard tab ----------------
    Component {
        id: dashboardTab

        Item {
            id: dash

            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }

            readonly property var player: {
                const all = Mpris.players.values;
                const playing = all.filter(p => p.isPlaying);
                return playing.length > 0 ? playing[0] : (all.length > 0 ? all[0] : null);
            }

            readonly property int day: clock.date.getDate()
            readonly property int month: clock.date.getMonth() + 1
            readonly property int year: clock.date.getFullYear()
            readonly property int daysInMonth: new Date(year, month, 0).getDate()
            readonly property int firstDay: {
                const d = new Date(year, month - 1, 1).getDay();
                return d === 0 ? 7 : d;
            }
            readonly property int weeks: Math.ceil((firstDay - 1 + daysInMonth) / 7)

            Row {
                anchors.fill: parent
                spacing: 10

                // ---- time card ----
                Rectangle {
                    width: 150
                    height: parent.height
                    radius: 12
                    color: Palette.card
                    border.width: 1
                    border.color: Palette.border

                    Column {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            id: dashboardTime
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatTime(clock.date, "h:mm AP")
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 24
                            color: Palette.ink
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: dashboardTime.implicitWidth
                            height: 1
                            color: Palette.border
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatDate(clock.date, "ddd, d")
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                            color: Palette.ink
                        }
                    }
                }

                // ---- system + calendar ----
                Column {
                    width: 296
                    height: parent.height
                    spacing: 10

                    Rectangle {
                        width: parent.width
                        height: 84
                        radius: 12
                        color: Palette.cardSoft
                        border.width: 1
                        border.color: Palette.border

                        Row {
                            anchors {
                                fill: parent
                                margins: 10
                            }
                            spacing: 10

                            Rectangle {
                                width: 64
                                height: 64
                                radius: 8
                                color: Palette.cardDeep

                                Image {
                                    anchors.fill: parent
                                    source: dash.player ? dash.player.trackArtUrl : ""
                                    fillMode: Image.PreserveAspectCrop
                                    clip: true
                                    visible: source !== ""
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: ""
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 24
                                    color: Palette.inkSoft
                                    visible: !dash.player || dash.player.trackArtUrl === ""
                                }
                            }

                            Column {
                                width: 190
                                spacing: 6
                                anchors.verticalCenter: parent.verticalCenter

                                Item {
                                    width: parent.width
                                    height: 14

                                    Text {
                                        anchors {
                                            left: parent.left
                                            verticalCenter: parent.verticalCenter
                                        }
                                        width: parent.width - 44
                                        text: dash.player && dash.player.trackTitle ? dash.player.trackTitle : "No media playing"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 10
                                        color: Palette.ink
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        anchors {
                                            right: parent.right
                                            verticalCenter: parent.verticalCenter
                                        }
                                        text: "Lyrics"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 8
                                        color: Palette.highlight
                                        visible: Lyrics.available

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: Ui.setLyrics(true)
                                        }
                                    }
                                }

                                Text {
                                    width: parent.width
                                    text: dash.player && dash.player.trackArtist ? dash.player.trackArtist : "—"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 9
                                    color: Palette.inkSoft
                                    elide: Text.ElideRight
                                }

                                Row {
                                    spacing: 12
                                    MiniCtrl {
                                        glyph: ""
                                        action: () => { if (dash.player && dash.player.canGoPrevious) dash.player.previous(); }
                                    }
                                    MiniCtrl {
                                        glyph: dash.player && dash.player.isPlaying ? "" : ""
                                        action: () => { if (dash.player && dash.player.canTogglePlaying) dash.player.togglePlaying(); }
                                    }
                                    MiniCtrl {
                                        glyph: ""
                                        action: () => { if (dash.player && dash.player.canGoNext) dash.player.next(); }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: parent.height - 94
                        radius: 12
                        color: Palette.card
                        border.width: 1
                        border.color: Palette.border

                        Column {
                            anchors {
                                fill: parent
                                margins: 12
                            }
                            spacing: 8

                            Item {
                                width: parent.width
                                height: 18

                                Text {
                                    anchors {
                                        left: parent.left
                                        verticalCenter: parent.verticalCenter
                                    }
                                    text: "Calendar"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 9
                                    color: Ui.showLyrics ? Palette.inkSoft : Palette.highlight
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Ui.showLyrics = false
                                    }
                                }

                                Text {
                                    anchors {
                                        right: parent.right
                                        verticalCenter: parent.verticalCenter
                                    }
                                    text: "Lyrics"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 9
                                    color: Ui.showLyrics ? Palette.highlight : Palette.inkSoft
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Ui.showLyrics = true
                                    }
                                }
                            }

                            CalendarView {
                                visible: !Ui.showLyrics
                                width: parent.width
                            }

                            LyricsView {
                                visible: Ui.showLyrics
                                width: parent.width
                                height: 155
                            }
                        }
                    }
                }

                // ---- performance bars ----
                Rectangle {
                    width: 150
                    height: parent.height
                    radius: 12
                    color: Palette.card
                    border.width: 1
                    border.color: Palette.border

                    Column {
                        anchors.centerIn: parent
                        spacing: 14

                        Meter { name: "CPU"; value: Info.cpu }
                        Meter { name: "MEM"; value: Info.mem }
                        Meter { name: "GPU"; value: Info.gpu }
                    }
                }
            }
        }
    }

    // ---------------- Status tab ----------------
    Component {
        id: statusTab

        Item {
            Row {
                anchors.fill: parent
                spacing: 10

                StatusCard {
                    glyph: ""
                    label: "OS"
                    value: Info.distro
                }

                StatusCard {
                    glyph: "▦"
                    label: "WINDOW MANAGER"
                    value: "i3"
                }

                StatusCard {
                    glyph: "◷"
                    label: "UPTIME"
                    value: Info.uptime
                }
            }
        }
    }
}

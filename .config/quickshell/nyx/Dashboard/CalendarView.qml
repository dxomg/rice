import QtQuick
import Quickshell
import "palette.js" as Palette

Item {
    id: root

    width: 296

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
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

    implicitHeight: 20 + weeks * 22 + 20

    Column {
        anchors.fill: parent
        spacing: 6

        Text {
            width: parent.width
            text: Qt.formatDate(clock.date, "MMMM yyyy")
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            font.bold: true
            color: Palette.accent
            horizontalAlignment: Text.AlignHCenter
        }

        Row {
            width: parent.width
            Repeater {
                model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                Text {
                    width: 38
                    text: modelData
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 8
                    color: Palette.inkSoft
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        Grid {
            width: 266
            rows: root.weeks
            columns: 7
            spacing: 0

            Repeater {
                model: root.weeks * 7
                delegate: Item {
                    width: 38
                    height: 22
                    readonly property int cell: index + 2 - root.firstDay

                    Rectangle {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        radius: 10
                        color: Palette.highlight
                        visible: cell === root.day
                    }
                    Text {
                        anchors.centerIn: parent
                        text: cell > 0 && cell <= root.daysInMonth ? cell : ""
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 9
                        color: cell === root.day ? Palette.paper : Palette.ink
                    }
                }
            }
        }
    }
}

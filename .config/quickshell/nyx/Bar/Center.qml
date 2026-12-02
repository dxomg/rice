// Centre island: clock button that opens the Catppuccin dashboard.
import QtQuick
import Quickshell
import qs
import qs.Bar

Island {
    id: root

    clicked: () => Ui.toggleDashboard()

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    rowData: [
        Text {
            text: Qt.formatTime(clock.date, "hh:mm AP")
            font.family: Theme.fontFamily
            font.pixelSize: 10
            color: Theme.pink
        }
    ]
}

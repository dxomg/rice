// One transparent 40px strip per screen; the three islands float inside it.
// Click-through mask keeps only the islands interactive.
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs
import qs.Bar
import qs.Panel
import qs.Notify
import qs.Dashboard
import qs.Widgets
import qs.Common

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData

            // Present stays true for the duration of the close animation so
            // the popup doesn't vanish before it has faded out.
            property bool panelPresent: false
            property bool dashboardPresent: false
            property bool osdPresent: false
            property bool contextPresent: false

            // Keep the last measured heights while content unloads: a jump to
            // zero makes QWindow::setGeometry segfault on this Qt build.
            property real panelHeight: 0
            property real noticeHeight: 0

            readonly property bool panelWanted: Ui.panelOpen && Ui.panelScreen === bar.screen
            readonly property bool dashboardWanted: Ui.dashboardOpen && (!I3.focusedMonitor || I3.focusedMonitor.name === bar.screen.name)
            readonly property bool osdWanted: Notify.osdVisible && (Notify.screenName === "" || Notify.screenName === bar.screen.name)
            readonly property bool contextWanted: WidgetState.contextWidget !== "" && bar.screen === Quickshell.screens[0]

            ExitAnimation {
                id: panelExit
                duration: 180
                toScale: 0.98
                onDone: bar.panelPresent = false
            }
            ExitAnimation {
                id: dashboardExit
                duration: 200
                toScale: 0.98
                onDone: bar.dashboardPresent = false
            }
            ExitAnimation {
                id: osdExit
                duration: 160
                toScale: 0.96
                onDone: bar.osdPresent = false
            }
            ExitAnimation {
                id: contextExit
                duration: 140
                toScale: 0.98
                onDone: bar.contextPresent = false
            }

            function syncPanel(): void {
                if (bar.panelWanted) {
                    if (panelExit.running) {
                        panelExit.stop();
                        const item = panelLoader.item;
                        if (item) {
                            item.opacity = 1;
                            item.scale = 1;
                            if (item.playEnter)
                                item.playEnter();
                        }
                    }
                    bar.panelPresent = true;
                    return;
                }
                if (bar.panelPresent) {
                    panelExit.target = panelLoader.item;
                    panelExit.play();
                }
            }

            function syncDashboard(): void {
                if (bar.dashboardWanted) {
                    if (dashboardExit.running) {
                        dashboardExit.stop();
                        const item = dashboardLoader.item;
                        if (item) {
                            item.opacity = 1;
                            item.scale = 1;
                            if (item.playEnter)
                                item.playEnter();
                        }
                    }
                    bar.dashboardPresent = true;
                    return;
                }
                if (bar.dashboardPresent) {
                    dashboardExit.target = dashboardLoader.item;
                    dashboardExit.play();
                }
            }

            function syncOsd(): void {
                if (bar.osdWanted) {
                    if (osdExit.running) {
                        osdExit.stop();
                        osdContent.opacity = 1;
                        osdContent.scale = 1;
                    }
                    bar.osdPresent = true;
                    return;
                }
                if (bar.osdPresent) {
                    osdExit.target = osdContent;
                    osdExit.play();
                }
            }

            function syncContext(): void {
                if (bar.contextWanted) {
                    if (contextExit.running) {
                        contextExit.stop();
                        menuContent.opacity = 1;
                        menuContent.scale = 1;
                    }
                    bar.contextPresent = true;
                    return;
                }
                if (bar.contextPresent) {
                    contextExit.target = menuContent;
                    contextExit.play();
                }
            }

            onPanelWantedChanged: bar.syncPanel()
            onDashboardWantedChanged: bar.syncDashboard()
            onOsdWantedChanged: bar.syncOsd()
            onContextWantedChanged: bar.syncContext()

            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 40
            color: "transparent"
            surfaceFormat.opaque: false
            exclusiveZone: 40

            mask: Region {
                Region { item: workspaces; radius: Theme.islandRadius }
                Region { item: center; radius: Theme.islandRadius }
                Region { item: statsView; radius: Theme.islandRadius }
            }

            Workspaces {
                id: workspaces
                anchors {
                    left: parent.left
                    leftMargin: Theme.edgeGap
                    top: parent.top
                    topMargin: Theme.edgeGap
                }
            }

            Center {
                id: center
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: parent.top
                    topMargin: Theme.edgeGap
                }
            }

            StatsView {
                id: statsView
                screenObj: bar.screen
                anchors {
                    right: parent.right
                    rightMargin: Theme.edgeGap
                    top: parent.top
                    topMargin: Theme.edgeGap
                }
            }

            PopupWindow {
                id: panelPopup
                visible: bar.panelPresent
                grabFocus: bar.panelWanted
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: bar.screen.width - 376
                anchor.rect.y: 34

                implicitWidth: 360
                implicitHeight: panelLoader.implicitHeight > 0 ? panelLoader.implicitHeight : Math.max(bar.panelHeight, 1)

                Loader {
                    id: panelLoader
                    active: bar.panelPresent
                    sourceComponent: Component { Panel {} }
                }
            }

            // Pastel dashboard, opened by clicking the centre clock ($mod+m).
            PopupWindow {
                id: dashboardPopup
                visible: bar.dashboardPresent
                grabFocus: bar.dashboardWanted
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: (bar.screen.width - 640) / 2
                anchor.rect.y: 36

                implicitWidth: 640
                implicitHeight: 390

                Loader {
                    id: dashboardLoader
                    active: bar.dashboardPresent
                    sourceComponent: Component { Dashboard {} }
                }
            }

            // Notifications and OSD are popups anchored to the bar so i3
            // never manages them as windows or cuts the tiling grid.
            PopupWindow {
                id: notifications
                visible: Notify.count > 0 && (Notify.screenName === "" || Notify.screenName === bar.screen.name)
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: bar.screen.width - 348
                anchor.rect.y: 48

                implicitWidth: 340
                implicitHeight: cards.implicitHeight > 0 ? cards.implicitHeight : Math.max(bar.noticeHeight, 1)

                Notifications { id: cards }
            }

            PopupWindow {
                id: osd
                visible: bar.osdPresent
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: (bar.screen.width - 190) / 2
                anchor.rect.y: 72

                implicitWidth: 190
                implicitHeight: 50

                Osd { id: osdContent }
            }

            // Desktop widgets are unmanaged popups: i3 never sees them.
            PopupWindow {
                visible: WidgetState.visible("clock") && bar.screen === Quickshell.screens[0]
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: (WidgetState.positions.clock || [220, 110])[0]
                anchor.rect.y: (WidgetState.positions.clock || [220, 110])[1]

                implicitWidth: (WidgetState.sizes.clock || [220, 110])[0]
                implicitHeight: (WidgetState.sizes.clock || [220, 110])[1]
                width: (WidgetState.sizes.clock || [220, 110])[0]
                height: (WidgetState.sizes.clock || [220, 110])[1]

                ClockWidget {
                    anchors.fill: parent
                }
            }

            PopupWindow {
                visible: WidgetState.visible("stats") && bar.screen === Quickshell.screens[0]
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: (WidgetState.positions.stats || [220, 110])[0]
                anchor.rect.y: (WidgetState.positions.stats || [220, 110])[1]

                implicitWidth: (WidgetState.sizes.stats || [220, 110])[0]
                implicitHeight: (WidgetState.sizes.stats || [220, 110])[1]
                width: (WidgetState.sizes.stats || [220, 110])[0]
                height: (WidgetState.sizes.stats || [220, 110])[1]

                StatsWidget {
                    anchors.fill: parent
                }
            }

            PopupWindow {
                visible: WidgetState.visible("media") && bar.screen === Quickshell.screens[0]
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: (WidgetState.positions.media || [260, 110])[0]
                anchor.rect.y: (WidgetState.positions.media || [260, 110])[1]

                implicitWidth: (WidgetState.sizes.media || [260, 110])[0]
                implicitHeight: (WidgetState.sizes.media || [260, 110])[1]
                width: (WidgetState.sizes.media || [260, 110])[0]
                height: (WidgetState.sizes.media || [260, 110])[1]

                MediaWidget {
                    anchors.fill: parent
                }
            }

            PopupWindow {
                visible: WidgetState.visible("lyrics") && bar.screen === Quickshell.screens[0]
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: (WidgetState.positions.lyrics || [260, 110])[0]
                anchor.rect.y: (WidgetState.positions.lyrics || [260, 110])[1]

                implicitWidth: (WidgetState.sizes.lyrics || [260, 110])[0]
                implicitHeight: (WidgetState.sizes.lyrics || [260, 110])[1]
                width: (WidgetState.sizes.lyrics || [260, 110])[0]
                height: (WidgetState.sizes.lyrics || [260, 110])[1]

                LyricsWidget {
                    anchors.fill: parent
                }
            }

            // Wallpaper crossfade: unmanaged fullscreen popup, no i3 window.
            PopupWindow {
                visible: Ui.wallpaperTransition !== "" && Motion.enabled && bar.screen === Quickshell.screens[0]
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: 0
                anchor.rect.y: 0
                implicitWidth: bar.screen.width
                implicitHeight: bar.screen.height

                WallpaperTransition {}
            }

            // Right-click menu for desktop widgets.
            PopupWindow {
                visible: bar.contextPresent
                grabFocus: false
                color: "transparent"
                surfaceFormat.opaque: false

                anchor.window: bar
                anchor.rect.x: WidgetState.contextX
                anchor.rect.y: WidgetState.contextY
                implicitWidth: 160
                implicitHeight: 126

                WidgetMenu { id: menuContent }
            }

            Connections {
                target: panelLoader
                function onImplicitHeightChanged() {
                    if (panelLoader.implicitHeight > 0)
                        bar.panelHeight = panelLoader.implicitHeight;
                }
            }
            Connections {
                target: cards
                function onImplicitHeightChanged() {
                    if (cards.implicitHeight > 0)
                        bar.noticeHeight = cards.implicitHeight;
                }
            }
        }
    }
}

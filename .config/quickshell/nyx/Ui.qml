pragma Singleton

// Shared UI state. Exposed over IPC so i3 keybindings can drive it with
// `qs ipc call ui <function>`.
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs

Singleton {
    id: root

    property bool showDate: false
    property bool panelOpen: false
    property var panelScreen: null
    property bool launcherOpen: false
    property var launcherScreen: null
    property bool locked: false
    property string wallpaperTransition: ""
    property bool dashboardOpen: false
    property int dashboardTab: 0
    property bool showLyrics: false

    function toggleAnimations(): void { Motion.toggle(); }
    function setAnimations(enabled: bool): void { Motion.set(enabled); }

    function toggleCenter(): void {
        root.showDate = !root.showDate;
    }

    function setCenter(mode: string): void {
        root.showDate = mode === "date";
    }

    function togglePanelFor(screen): void {
        if (root.panelOpen && root.panelScreen === screen) {
            root.panelOpen = false;
            return;
        }
        root.panelScreen = screen;
        root.panelOpen = true;
    }

    // IPC entry point: open on the currently focused monitor, or close.
    function togglePanel(): void {
        if (root.panelOpen) {
            root.panelOpen = false;
            return;
        }
        const monitor = I3.focusedMonitor;
        const screen = monitor ? Quickshell.screens.find(s => s.name === monitor.name) : null;
        root.panelScreen = screen || Quickshell.screens[0] || null;
        root.panelOpen = true;
    }

    function setPanel(open: bool): void {
        if (open && !root.panelScreen) {
            const monitor = I3.focusedMonitor;
            const screen = monitor ? Quickshell.screens.find(s => s.name === monitor.name) : null;
            root.panelScreen = screen || Quickshell.screens[0] || null;
        }
        root.panelOpen = open;
    }

    function focusedScreen() {
        const monitor = I3.focusedMonitor;
        const screen = monitor ? Quickshell.screens.find(s => s.name === monitor.name) : null;
        return screen || Quickshell.screens[0] || null;
    }

    Process { id: launcherFocus }
    Process { id: lyricsTui }

    Timer {
        id: wallpaperTimer
        interval: 900
        onTriggered: root.wallpaperTransition = ""
    }

    function showWallpaperTransition(path: string): void {
        root.wallpaperTransition = "file://" + path;
        wallpaperTimer.restart();
    }

    function openLyricsTui(): void {
        lyricsTui.exec([
            "alacritty", "--title", "nyx-lyrics", "-e",
            "/home/dxomg/.local/bin/lyrics"
        ]);
    }

    // Click-away without an extra X window: i3 reports every focus change.
    Process {
        command: ["stdbuf", "-oL", "i3-msg", "-t", "subscribe", "-m", "[\"window\"]"]
        running: true

        stdout: SplitParser {
            onRead: data => {
                let event = null;
                try { event = JSON.parse(data); } catch (e) { return; }
                if (event.change !== "focus")
                    return;
                if (root.dashboardOpen || root.panelOpen) {
                    root.dashboardOpen = false;
                    root.panelOpen = false;
                }
            }
        }
    }

    function focusLauncher(): void {
        launcherFocus.exec(["i3-msg", "[title=\"nyx-launcher\"] focus"]);
    }

    function toggleLauncher(): void {
        root.launcherOpen = !root.launcherOpen;
        if (root.launcherOpen) {
            root.launcherScreen = root.focusedScreen();
            root.focusLauncher();
        }
    }

    function setLauncher(open: bool): void {
        root.launcherOpen = open;
        if (open) {
            root.launcherScreen = root.focusedScreen();
            root.focusLauncher();
        }
    }

    // i3 grabs Escape globally, so the launcher's own Keys.onEscapePressed
    // never sees it. The i3 binding calls this to close the search dialog
    // and dismiss any widget context menu.
    function dismiss(): void {
        WidgetState.closeContext();
        if (root.launcherOpen)
            root.launcherOpen = false;
    }

    function lock(): void {
        root.launcherOpen = false;
        root.panelOpen = false;
        root.locked = true;
    }

    function unlock(): void {
        root.locked = false;
    }

    function toggleDashboard(): void {
        root.dashboardOpen = !root.dashboardOpen;
    }

    function setDashboard(open: bool): void {
        root.dashboardOpen = open;
    }

    function setDashboardTab(tab: int): void {
        root.dashboardTab = tab;
    }

    function setLyrics(show: bool): void {
        root.showLyrics = show;
    }

    IpcHandler {
        target: "ui"

        function toggleAnimations(): void { root.toggleAnimations(); }
        function setAnimations(enabled: bool): void { root.setAnimations(enabled); }
        function getAnimations(): bool { return Motion.enabled; }

        function toggleCenter(): void { root.toggleCenter(); }
        function setCenter(mode: string): void { root.setCenter(mode); }
        function getCenter(): string { return root.showDate ? "date" : "music"; }

        function togglePanel(): void { root.togglePanel(); }
        function setPanel(open: bool): void { root.setPanel(open); }
        function getPanel(): bool { return root.panelOpen; }

        function toggleLauncher(): void { root.toggleLauncher(); }
        function setLauncher(open: bool): void { root.setLauncher(open); }
        function getLauncher(): bool { return root.launcherOpen; }
        function dismiss(): void { root.dismiss(); }

        function lock(): void { root.lock(); }
        function unlock(): void { root.unlock(); }
        function getLock(): bool { return root.locked; }

        function toggleDashboard(): void { root.toggleDashboard(); }
        function setDashboard(open: bool): void { root.setDashboard(open); }
        function setDashboardTab(tab: int): void { root.setDashboardTab(tab); }
        function getDashboard(): bool { return root.dashboardOpen; }
        function setLyrics(show: bool): void { root.showLyrics = show; }
        function getLyrics(): bool { return root.showLyrics; }
        function openLyricsTui(): void { root.openLyricsTui(); }
        function wallpaper(path: string): void { root.showWallpaperTransition(path); }
        function drag(name: string, x: int, y: int): void { DragTracker.start(name, x, y); }
    }
}

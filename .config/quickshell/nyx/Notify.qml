pragma Singleton

// Notification daemon + OSD state.
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Services.Notifications
import qs

Singleton {
    id: root

    readonly property var model: notices
    readonly property int count: notices.count

    property bool osdVisible: false
    property string osdGlyph: ""
    property string osdText: ""
    property string screenName: ""

    function currentScreenName(): string {
        return I3.focusedMonitor ? I3.focusedMonitor.name : "";
    }

    ListModel { id: notices }

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true

        onNotification: n => root.add(n)
    }

    Timer {
        id: osdTimer
        interval: 2200
        onTriggered: root.osdVisible = false
    }

    Timer {
        id: clearTimer
        onTriggered: notices.clear()
    }

    function add(n): void {
        n.tracked = true;
        root.screenName = root.currentScreenName();
        const seconds = 3;
        notices.append({
            nid: n.id,
            app: n.appName || "",
            title: n.summary || "",
            bodyText: n.body || "",
            iconName: n.appIcon || "",
            obj: n,
            timeout: Math.round(seconds * 1000),
            closing: false
        });
    }

    // Mark the card as closing so it can fade out; the view removes it from
    // the model when its exit animation finishes (finalizeDismiss).
    function dismiss(nid: int): void {
        for (let i = 0; i < notices.count; i++) {
            const item = notices.get(i);
            if (item.nid === nid) {
                if (item.closing)
                    return;
                notices.set(i, { closing: true });
                const n = item.obj;
                if (n) n.dismiss();
                return;
            }
        }
    }

    function finalizeDismiss(nid: int): void {
        for (let i = 0; i < notices.count; i++) {
            if (notices.get(i).nid === nid) {
                notices.remove(i);
                return;
            }
        }
    }

    function showOsd(glyph: string, text: string): void {
        root.screenName = root.currentScreenName();
        root.osdGlyph = glyph;
        root.osdText = text;
        root.osdVisible = true;
        osdTimer.restart();
    }

    IpcHandler {
        target: "notify"

        function osd(text: string): void { root.showOsd("", text); }
        function count(): int { return root.count; }
        function clear(): void {
            for (let i = 0; i < notices.count; i++) {
                const item = notices.get(i);
                if (!item.closing) {
                    notices.set(i, { closing: true });
                    const n = item.obj;
                    if (n) n.dismiss();
                }
            }
            clearTimer.interval = Motion.ms(180);
            clearTimer.restart();
        }
    }
}

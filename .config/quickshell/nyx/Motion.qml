pragma Singleton

// Global animation switch. Every animated property in the shell takes its
// duration from Motion.ms(), so setting this to false makes all UI changes
// instant without changing any of the underlying state.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool enabled: true

    readonly property string configPath: Quickshell.statePath("motion.conf")

    FileView {
        id: config
        path: root.configPath
        onLoaded: {
            if (config.text().trim() === "0")
                root.enabled = false;
        }
    }

    // Use this for every animation duration. Returns 0 when motion is off.
    function ms(duration: int): int {
        return root.enabled ? duration : 0;
    }

    function save(): void {
        config.setText((root.enabled ? "1" : "0") + "\n");
    }

    function set(value: bool): void {
        if (root.enabled === value)
            return;
        root.enabled = value;
        root.save();
    }

    function toggle(): void {
        root.set(!root.enabled);
    }
}

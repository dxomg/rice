pragma Singleton

// Catppuccin Mocha, tuned to match the existing i3/polybar setup.
import Quickshell
import QtQuick

Singleton {
    id: root

    // Base palette
    readonly property color base: "#1e1e2e"
    readonly property color mantle: "#181825"
    readonly property color surface: "#313244"
    readonly property color overlay: "#6c7086"
    readonly property color text: "#cdd6f4"
    readonly property color pink: "#f5c2e7"
    readonly property color mauve: "#cba6f7"
    readonly property color green: "#a6e3a1"
    readonly property color sapphire: "#89dceb"
    readonly property color peach: "#fab387"
    readonly property color red: "#f38ba8"

    // Islands: ~85% opaque base with a soft surface border.
    readonly property color islandBg: "#D91e1e2e"
    readonly property color islandBorder: "#D9313244"
    readonly property color islandHover: "#F2313244"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 9

    readonly property int islandHeight: 24
    readonly property int islandRadius: 8
    readonly property int edgeGap: 8
    readonly property int islandGap: 12
}

// Shared draggable card for desktop widgets.
import QtQuick
import QtQuick.Window
import Quickshell
import qs

Item {
    id: root

    required property string widgetName
    property var hostWindow: null
    default property alias content: inner.data

    implicitWidth: 220
    implicitHeight: 110

    readonly property real scaleFactor: Math.max(0.7, (width / 220 + height / 110) / 2)
    readonly property var cardPos: WidgetState.positions[root.widgetName] || [0, 0]

    ColorQuantizer {
        id: contrast
        source: WallpaperColors.quantizerSource
        imageRect: WallpaperColors.contrastRect(root.cardPos[0], root.cardPos[1], root.width, root.height)
        depth: 2
        rescaleSize: 32
    }

    readonly property bool lightBackground: {
        const c = contrast.colors.length > 0 ? contrast.colors[0] : "#1e1e2e";
        return (c.r * 299 + c.g * 587 + c.b * 114) / 1000 > 0.5;
    }
    readonly property color contentText: WidgetState.cardVisible[root.widgetName]
        ? Theme.text : (root.lightBackground ? "#11111b" : "#f5c2e7")
    readonly property color contentDim: WidgetState.cardVisible[root.widgetName]
        ? Theme.overlay : (root.lightBackground ? "#45475a" : "#a6adc8")

    Rectangle {
        visible: WidgetState.cardVisible[root.widgetName]
        anchors.fill: parent
        radius: 14 * root.scaleFactor
        color: "#EE1e1e2e"
        border.width: 1
        border.color: Theme.islandBorder
    }

    MouseArea {
        id: dragArea
        anchors.fill: parent
        enabled: !WidgetState.pinned[root.widgetName]
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property point lastLocal: Qt.point(0, 0)
        property var virtualPos: [0, 0]
        property bool dragging: false
        cursorShape: WidgetState.pinned[root.widgetName] ? Qt.ArrowCursor : Qt.DragMoveCursor

        onPressed: mouse => {
            if (mouse.button === Qt.RightButton) {
                const pos = WidgetState.positions[root.widgetName] || [0, 0];
                WidgetState.openContext(root.widgetName, pos[0] + mouse.x, pos[1] + mouse.y);
                return;
            }
            if (mouse.button !== Qt.LeftButton)
                return;
            const pos = WidgetState.positions[root.widgetName] || [0, 0];
            DragTracker.start(root.widgetName, pos[0], pos[1]);
            return;
        }
        onPositionChanged: mouse => {
            if (root.hostWindow || !dragging)
                return;
            const maxX = Math.max(0, Screen.width - root.width);
            const maxY = Math.max(0, Screen.height - root.height);
            virtualPos[0] += mouse.x - lastLocal.x;
            virtualPos[1] += mouse.y - lastLocal.y;
            lastLocal = Qt.point(mouse.x, mouse.y);
            const nx = Math.min(maxX, Math.max(0, virtualPos[0]));
            const ny = Math.min(maxY, Math.max(0, virtualPos[1]));
            WidgetState.moveWidget(root.widgetName, nx, ny, false);
        }
        onReleased: {
            if (root.hostWindow || !dragging)
                return;
            dragging = false;
            const grid = 20;
            const current = WidgetState.positions[root.widgetName] || [0, 0];
            WidgetState.moveWidget(
                root.widgetName,
                Math.round(current[0] / grid) * grid,
                Math.round(current[1] / grid) * grid,
                true
            );
        }
    }

    Column {
        id: inner
        width: parent.width - 24 * root.scaleFactor
        anchors.centerIn: parent
        spacing: 6 * root.scaleFactor
    }

    CornerResizer {
        widgetName: root.widgetName
        hostWindow: root.hostWindow
        corner: "tl"
        anchors { top: parent.top; left: parent.left }
    }

    CornerResizer {
        widgetName: root.widgetName
        hostWindow: root.hostWindow
        corner: "tr"
        anchors { top: parent.top; right: parent.right }
    }

    CornerResizer {
        widgetName: root.widgetName
        hostWindow: root.hostWindow
        corner: "bl"
        anchors { bottom: parent.bottom; left: parent.left }
    }

    CornerResizer {
        widgetName: root.widgetName
        hostWindow: root.hostWindow
        corner: "br"
        anchors { bottom: parent.bottom; right: parent.right }
    }
}

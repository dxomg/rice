import QtQuick
import qs

Item {
    id: root

    required property string widgetName
    required property string corner
    property var hostWindow: null

    readonly property int edges: {
        let value = 0;
        if (root.corner.indexOf("l") !== -1) value |= Qt.LeftEdge;
        if (root.corner.indexOf("r") !== -1) value |= Qt.RightEdge;
        if (root.corner.indexOf("t") !== -1) value |= Qt.TopEdge;
        if (root.corner.indexOf("b") !== -1) value |= Qt.BottomEdge;
        return value;
    }

    width: 18
    height: 18

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: !WidgetState.pinned[root.widgetName]
        cursorShape: WidgetState.pinned[root.widgetName]
            ? Qt.ArrowCursor
            : (root.corner === "tl" || root.corner === "br" ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor)

        property point lastLocal: Qt.point(0, 0)
        property var virtualSize: [220, 110]
        property var virtualPos: [0, 0]

        onPressed: mouse => {
            if (root.hostWindow) {
                root.hostWindow.startSystemResize(root.edges);
                return;
            }
            lastLocal = Qt.point(mouse.x, mouse.y);
            virtualSize = WidgetState.sizes[root.widgetName] || [220, 110];
            virtualPos = WidgetState.positions[root.widgetName] || [0, 0];
        }

        onPositionChanged: mouse => {
            if (root.hostWindow || !pressed)
                return;
            const dx = mouse.x - lastLocal.x;
            const dy = mouse.y - lastLocal.y;
            lastLocal = Qt.point(mouse.x, mouse.y);
            const left = root.corner.indexOf("l") !== -1;
            const top = root.corner.indexOf("t") !== -1;

            virtualSize[0] += left ? -dx : dx;
            virtualSize[1] += top ? -dy : dy;
            if (left) virtualPos[0] += dx;
            if (top) virtualPos[1] += dy;

            const width = Math.max(160, virtualSize[0]);
            const height = Math.max(90, virtualSize[1]);
            const x = Math.max(0, virtualPos[0]);
            const y = Math.max(0, virtualPos[1]);

            WidgetState.resizeWidget(root.widgetName, width, height, false);
            WidgetState.moveWidget(root.widgetName, x, y, false);
        }

        onReleased: {
            if (root.hostWindow)
                return;
            const grid = 20;
            const pos = WidgetState.positions[root.widgetName] || [0, 0];
            WidgetState.moveWidget(
                root.widgetName,
                Math.round(pos[0] / grid) * grid,
                Math.round(pos[1] / grid) * grid,
                true
            );
        }
    }
}

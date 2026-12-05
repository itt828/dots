import QtQuick
import Quickshell
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Item {
    id: root

    // Track ancestor positions so the mask also updates when an entire row moves.
    readonly property point positionInWindow: {
        let x = 0;
        let y = 0;
        for (let item = root; item; item = item.parent) {
            x += item.x;
            y += item.y;
        }
        return Qt.point(x, y);
    }

    readonly property Region inputRegion: Region {
        x: Math.floor(root.positionInWindow.x)
        y: Math.floor(root.positionInWindow.y)
        width: root.visible ? Math.ceil(root.width) : 0
        height: root.visible ? Math.ceil(root.height) : 0
        radius: background.radius
    }

    implicitHeight: Tokens.layout.barContentHeight

    Ui.WindowShadow {
        surface: background
        preset: Tokens.shadow.bar
    }

    Rectangle {
        id: background

        anchors.fill: parent
        color: Colors.surface.panel
        radius: Math.min(Tokens.layout.barContentHeight / 2, width / 2)
        border.color: Colors.border.subtle
        border.width: Tokens.stroke.border

        Behavior on color {
            Ui.ColorAnimation {}
        }
    }
}

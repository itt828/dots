pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.ui.theme

Scope {
    id: root

    required property bool active
    required property string prompt
    required property font promptFont
    required property real dimOpacity
    required property real selectionOpacity
    required property int selectionBorderWidth

    signal selected(string geometry)
    signal canceled()

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: selector

            required property ShellScreen modelData
            property real startX: 0
            property real startY: 0
            property real currentX: 0
            property real currentY: 0

            screen: modelData
            visible: root.active
            color: Theme.withAlpha(Theme.textPrimary, root.dimOpacity)
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            Rectangle {
                x: Math.min(selector.startX, selector.currentX)
                y: Math.min(selector.startY, selector.currentY)
                width: Math.abs(selector.currentX - selector.startX)
                height: Math.abs(selector.currentY - selector.startY)
                visible: selectionArea.pressed
                color: Theme.withAlpha(Theme.mustard800, root.selectionOpacity)
                border.color: Theme.mustard800
                border.width: root.selectionBorderWidth
            }

            Text {
                anchors {
                    top: parent.top
                    topMargin: 32
                    horizontalCenter: parent.horizontalCenter
                }
                text: root.prompt
                font: root.promptFont
                color: Theme.surface
                style: Text.Outline
                styleColor: "#80000000"
            }

            MouseArea {
                id: selectionArea

                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.CrossCursor
                onPressed: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        root.canceled();
                        return;
                    }
                    selector.startX = mouse.x;
                    selector.startY = mouse.y;
                    selector.currentX = mouse.x;
                    selector.currentY = mouse.y;
                }
                onPositionChanged: mouse => {
                    if (pressed && (pressedButtons & Qt.LeftButton)) {
                        selector.currentX = mouse.x;
                        selector.currentY = mouse.y;
                    }
                }
                onReleased: mouse => {
                    if (!root.active || mouse.button !== Qt.LeftButton)
                        return;
                    const x = Math.round(Math.min(selector.startX, mouse.x) + (selector.modelData.x || 0));
                    const y = Math.round(Math.min(selector.startY, mouse.y) + (selector.modelData.y || 0));
                    const width = Math.round(Math.abs(mouse.x - selector.startX));
                    const height = Math.round(Math.abs(mouse.y - selector.startY));
                    if (width < 4 || height < 4) {
                        root.canceled();
                        return;
                    }
                    root.selected(x + "," + y + " " + width + "x" + height);
                }
            }
        }
    }
}

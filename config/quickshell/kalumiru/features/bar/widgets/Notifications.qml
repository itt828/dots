import QtQuick
import qs.design.components as Ui
import qs.design.foundations

Rectangle {
    id: root
    implicitWidth: display.implicitWidth + 16
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    radius: Tokens.corner.md
    color: "transparent"
    scale: area.pressed ? 0.94 : 1
    Behavior on scale {
        Ui.NumberAnimation {
            duration: Motion.fast
        }
    }

    required property var notificationService
    signal clicked()

    Ui.HighlightEffect {
        id: highlight
        cornerRadius: root.radius
    }

    Connections {
        target: notificationService
        function onDndChanged() {
            highlight.flash();
        }
    }

    property int lastCount: notificationService.history.count
    readonly property bool iconOnly: lastCount === 0
    onLastCountChanged: {
        highlight.flash();
    }

    HoverHandler {
        id: statusHover
    }

    Ui.HoverBackground {
        hovered: statusHover.hovered
    }

    Ui.IconLabel {
        id: display
        hoverBackground: false
        hovered: statusHover.hovered
        anchors.centerIn: parent
        icon: notificationService.dnd ? Icons.bellSlash : Icons.bell
        text: root.iconOnly ? "" : root.lastCount.toString()
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

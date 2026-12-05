import QtQuick
import qs.core.ui.foundations
import qs.core.ui.components as Ui
Rectangle {
    id: root
    implicitWidth: display.implicitWidth + 20
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    radius: height / 2
    color: "transparent"
    scale: area.pressed ? 0.94 : 1
    Behavior on scale {
        Ui.NumberAnimation {
            duration: Tokens.motion.fast
        }
    }

    required property var volumeService
    property bool isMuted: volumeService.sourceMuted
    onIsMutedChanged: highlight.flash()

    Ui.HighlightEffect {
        id: highlight
        cornerRadius: root.radius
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
        icon: isMuted ? Icons.microphoneSlash : Icons.microphone
        color: isMuted ? Colors.content.secondary : Colors.content.primary
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: volumeService.toggleSourceMute()
        hoverEnabled: true
        Ui.ToolTip {
            hovered: parent.containsMouse
            text: root.volumeService.sourceName
        }
    }
}

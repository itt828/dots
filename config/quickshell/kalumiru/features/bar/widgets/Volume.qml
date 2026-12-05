import QtQuick
import qs.core.ui.foundations
import qs.core
import qs.core.ui.components as Ui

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
            duration: Tokens.motion.fast
        }
    }

    onCurrentVolumeChanged: highlight.flash()
    onIsMutedChanged: highlight.flash()

    required property string outputName
    required property var volumeService
    property real currentVolume: volumeService.volume
    property bool isMuted: volumeService.muted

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
        text: Math.round(currentVolume * 100) + "%"

        icon: {
            if (isMuted)
                return Icons.volumeMuted;
            if (currentVolume > 0.45)
                return Icons.volumeHigh;
            if (currentVolume > 0.0)
                return Icons.volumeMedium;
            return Icons.volumeLow;
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        onClicked: Overlays.controlCenter.open(root.outputName, { page: "audio" })
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        Ui.ToolTip {
            hovered: parent.containsMouse
            text: root.volumeService.sinkName
        }
    }
}

import QtQuick
import qs.core.ui.foundations

Rectangle {
    id: root

    property color highlightColor: Colors.action.primary.background
    property real maxOpacity: 0.4
    property int flashInDuration: 100
    property int flashOutDuration: 500
    property int cornerRadius: Tokens.corner.sm

    anchors.fill: parent
    color: highlightColor
    opacity: 0
    radius: cornerRadius

    function flash() {
        if (Tokens.motion.enabled)
            flashAnim.restart();
    }

    SequentialAnimation on opacity {
        id: flashAnim
        running: false
        NumberAnimation {
            to: root.maxOpacity
            duration: Math.round(root.flashInDuration * Tokens.motion.scale)
        }
        NumberAnimation {
            to: 0
            duration: Math.round(root.flashOutDuration * Tokens.motion.scale)
        }
    }
}

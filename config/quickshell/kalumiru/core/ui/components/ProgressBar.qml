import QtQuick
import qs.core.ui.foundations

Rectangle {
    id: root
    property int animationDuration: Tokens.motion.normal
    property int animationEasing: Easing.OutCubic
    property real from: 0
    property real to: 1
    property real value: 0
    implicitWidth: 160
    implicitHeight: 4
    radius: Tokens.corner.xs
    color: Colors.progress.track
    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, (root.value - root.from) / (root.to - root.from || 1)))
        Behavior on width {
            NumberAnimation {
                duration: root.animationDuration
                easing.type: root.animationEasing
            }
        }
        height: parent.height
        radius: Tokens.corner.xs
        color: Colors.progress.fill
    }
}

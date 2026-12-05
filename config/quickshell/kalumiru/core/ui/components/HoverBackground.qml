import QtQuick
import qs.core.ui.foundations

Rectangle {
    property bool hovered: false

    anchors.fill: parent
    radius: Tokens.corner.md
    color: Colors.interaction.backgroundHover
    opacity: hovered ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Tokens.motion.fast
        }
    }
}

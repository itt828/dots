import QtQuick
import qs.ui.theme

Rectangle {
    property bool hovered: false

    anchors.fill: parent
    radius: Tokens.corner.md
    color: Colors.interaction.backgroundHover
    opacity: hovered ? 1 : 0

    Behavior on opacity {
        QsNumberAnimation {
            duration: Tokens.motion.fast
        }
    }
}

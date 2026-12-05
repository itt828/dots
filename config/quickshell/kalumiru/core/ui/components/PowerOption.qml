import QtQuick
import qs.core.ui.foundations
import QtQuick.Layouts
import "."

Rectangle {
    id: root
    property string text: ""
    property string icon: ""
    signal clicked

    Layout.fillWidth: true
    height: 40
    color: mouseArea.pressed ? Colors.interaction.backgroundPressed : mouseArea.containsMouse ? Colors.interaction.backgroundHover : "transparent"
    radius: Tokens.corner.sm
    scale: mouseArea.pressed ? 0.97 : 1
    Behavior on scale {
        NumberAnimation {
            duration: Tokens.motion.fast
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.base
        anchors.rightMargin: Tokens.space.base
        spacing: Tokens.space.base

        Icon {
            icon: root.icon
            size: Tokens.icon.sm
            visible: root.icon !== ""
        }

        Text {
            font.pixelSize: Tokens.font.size.body
            font.weight: Tokens.font.weight.regular
            font.family: Tokens.font.family.ui
            text: root.text
            color: Colors.content.primary
            Layout.fillWidth: true
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
        cursorShape: Qt.PointingHandCursor
    }
}

import QtQuick
import QtQuick.Layouts
import qs.design.components as Ui
import qs.design.foundations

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
        Ui.NumberAnimation {
            duration: Motion.fast
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.base
        anchors.rightMargin: Tokens.space.base
        spacing: Tokens.space.base

        Ui.Icon {
            icon: root.icon
            size: Tokens.icon.sm
            visible: root.icon !== ""
        }

        Text {
            font.pixelSize: Typography.size.body
            font.weight: Typography.weight.regular
            font.family: Typography.family.ui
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

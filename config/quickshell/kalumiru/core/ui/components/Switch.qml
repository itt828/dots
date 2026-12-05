import QtQuick
import qs.core.ui.foundations

Rectangle {
    id: root
    property bool checked: false
    signal toggled(bool checked)
    implicitWidth: 36
    implicitHeight: 20
    radius: height / 2
    color: enabled ? (checked ? Colors.toggle.trackOn : Colors.toggle.trackOff) : Colors.interaction.backgroundDisabled
    opacity: enabled ? 1 : 0.4
    Behavior on color {
        ColorAnimation {}
    }
    Behavior on opacity {
        NumberAnimation {}
    }
    activeFocusOnTab: true
    Rectangle {
        anchors.fill: parent
        anchors.margins: -Tokens.stroke.focusOutset
        radius: root.radius + Tokens.stroke.focusOutset
        visible: root.activeFocus
        color: "transparent"
        border.width: Tokens.stroke.focus
        border.color: Colors.focus.ring
    }
    function toggle() {
        toggled(!checked);
    }
    Rectangle {
        x: root.checked ? root.width - width - 2 : 2
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        radius: height / 2
        color: !root.enabled ? Colors.content.disabled : root.checked ? Colors.toggle.thumbOn : Colors.toggle.thumbOff
        scale: area.pressed ? 0.9 : 1
        Behavior on scale {
            NumberAnimation {
                duration: Tokens.motion.fast
            }
        }
        Behavior on color {
            ColorAnimation {}
        }
        Behavior on x {
            NumberAnimation {}
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggle()
    }
    Keys.onSpacePressed: toggle()
}

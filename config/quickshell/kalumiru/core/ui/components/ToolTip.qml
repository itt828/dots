import QtQuick
import qs.core.ui.foundations

Item {
    id: root
    property string text: ""
    property bool hovered: false
    property real reveal: hovered && delay.ready ? 1 : 0
    visible: reveal > 0
    opacity: reveal
    Behavior on reveal {
        NumberAnimation {
            duration: Tokens.motion.fast
        }
    }
    implicitWidth: label.implicitWidth + 20
    implicitHeight: label.implicitHeight + 16
    x: Math.min(0, parent.width - width)
    y: parent.height + 10 - 3 * (1 - reveal)
    z: 100
    WindowShadow {
        surface: background
    }
    Rectangle {
        id: background
        anchors.fill: parent
        color: Colors.surface.inverse
        radius: Tokens.corner.md
    }
    Text {
        id: label
        font.weight: Tokens.font.weight.regular
        anchors.centerIn: parent
        text: root.text
        color: Colors.content.onInverse
        font.family: Tokens.font.family.ui
        font.pixelSize: Tokens.font.size.label
    }
    Timer {
        id: delay
        property bool ready: false
        interval: 500
        running: root.hovered
        onTriggered: ready = true
        onRunningChanged: if (!running)
            ready = false
    }
}

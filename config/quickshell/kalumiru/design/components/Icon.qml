import QtQuick
import qs.design.foundations

Item {
    id: root
    property string icon: ""
    property int size: Tokens.icon.sm
    property color color: Colors.content.primary

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    Text {
        font.weight: Typography.weight.regular
        anchors.fill: parent
        font.family: Typography.family.icon
        font.pixelSize: root.size
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.icon
        color: root.color
    }
}

import QtQuick
import qs.core.ui.foundations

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
        font.weight: Tokens.font.weight.regular
        anchors.fill: parent
        font.family: Tokens.font.family.icon
        font.pixelSize: root.size
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.icon
        color: root.color
    }
}

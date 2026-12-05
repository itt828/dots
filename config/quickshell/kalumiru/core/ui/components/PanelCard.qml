import QtQuick
import QtQuick.Layouts
import qs.core.ui.foundations

Rectangle {
    id: root

    default property alias body: content.data
    property int padding: Tokens.space.base
    property int spacing: Tokens.space.sm
    property bool highlighted: false

    Layout.fillWidth: true
    implicitHeight: content.implicitHeight + padding * 2
    radius: Tokens.corner.lg
    color: highlighted ? Colors.selection.item.background : Colors.surface.control
    border.color: Colors.border.subtle
    border.width: Tokens.stroke.border

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: root.padding
        spacing: root.spacing
    }
}

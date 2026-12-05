import QtQuick
import QtQuick.Layouts
import qs.ui.theme
import qs.ui.widgets

Item {
    id: root

    property alias icon: iconItem.icon
    property alias text: textItem.text
    property alias spacing: layout.spacing
    property alias iconSize: iconItem.size
    property bool hoverBackground: true
    property bool hovered: pointer.hovered
    property int maximumTextWidth: 184
    property color color: Colors.content.primary
    Behavior on color {
        QsColorAnimation {}
    }

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight
    width: implicitWidth
    height: implicitHeight

    HoverHandler {
        id: pointer
    }

    QsHoverBackground {
        anchors.margins: -Tokens.space.xs
        hovered: root.hoverBackground && root.hovered
    }

    RowLayout {
        id: layout
        anchors.fill: parent
        spacing: Tokens.space.md

        QsIcon {
            id: iconItem
            color: root.color
            size: Tokens.icon.md
            Layout.alignment: Qt.AlignVCenter
        }

        QsMarqueeText {
            id: textItem
            hovered: root.hovered
            color: root.color
            font.family: Tokens.font.family.ui
            font.pixelSize: Tokens.font.size.body
            font.weight: Tokens.font.weight.medium
            Layout.maximumWidth: root.maximumTextWidth
            visible: text !== ""
            Layout.alignment: Qt.AlignVCenter
        }
    }
}

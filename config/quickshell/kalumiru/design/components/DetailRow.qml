import QtQuick
import QtQuick.Layouts
import qs.design.foundations

RowLayout {
    id: root

    property string title: ""
    property string subtitle: ""
    property string icon: ""
    default property alias actions: trailing.data

    Layout.fillWidth: true
    spacing: Tokens.space.md

    Rectangle {
        Layout.preferredWidth: 34
        Layout.preferredHeight: 34
        radius: Tokens.corner.md
        color: Colors.surface.inset
        visible: root.icon !== ""

        Icon {
            anchors.centerIn: parent
            icon: root.icon
            size: Tokens.icon.md
            color: Colors.content.primary
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        spacing: Tokens.space.xxs

        MarqueeText {
            Layout.fillWidth: true
            text: root.title
            textFormat: Text.PlainText
            color: Colors.content.primary
            font.family: Typography.family.ui
            font.pixelSize: Typography.size.body
            font.weight: Typography.weight.semibold
        }
        MarqueeText {
            font.weight: Typography.weight.regular
            visible: root.subtitle !== ""
            Layout.fillWidth: true
            text: root.subtitle
            textFormat: Text.PlainText
            color: Colors.content.secondary
            font.family: Typography.family.ui
            font.pixelSize: Typography.size.label
        }
    }

    RowLayout {
        id: trailing
        spacing: Tokens.space.sm
        visible: children.length > 0
    }
}

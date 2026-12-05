import QtQuick
import QtQuick.Layouts
import qs.core.ui.foundations

Rectangle {
    id: root

    required property string title
    required property string subtitle
    property string icon: ""
    property bool active: false
    property bool compact: false
    signal clicked

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: compact ? Math.max(76, content.implicitHeight + 32) : Math.max(132, content.implicitHeight + 32)
    radius: Tokens.corner.lg
    color: {
        if (!enabled)
            return Colors.interaction.backgroundDisabled;
        if (active)
            return Colors.selection.item.background;
        if (area.pressed)
            return Colors.interaction.backgroundPressed;
        return area.containsMouse ? Colors.interaction.backgroundHover : Colors.surface.inset;
    }
    border.color: activeFocus ? Colors.focus.ring : enabled && active ? Colors.selection.item.indicator : Colors.border.subtle
    border.width: activeFocus ? Tokens.stroke.focus : Tokens.stroke.border
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.description: subtitle
    Accessible.onPressAction: if (enabled)
        clicked()

    GridLayout {
        id: content
        columns: 3
        columnSpacing: Tokens.space.md
        rowSpacing: Tokens.space.md
        anchors {
            top: root.compact ? undefined : parent.top
            verticalCenter: root.compact ? parent.verticalCenter : undefined
            left: parent.left
            right: parent.right
            margins: Tokens.space.xl
        }

        Icon {
            icon: root.icon
            size: Tokens.icon.md
            color: root.enabled ? (root.active ? Colors.selection.item.foreground : Colors.content.primary) : Colors.content.disabled
            Layout.row: 0
            Layout.column: 0
        }

        ColumnLayout {
            Layout.row: root.compact ? 0 : 1
            Layout.column: root.compact ? 1 : 0
            Layout.columnSpan: root.compact ? 1 : 3
            Layout.fillWidth: true
            spacing: root.compact ? Tokens.space.xs : Tokens.space.md

            Text {
                Layout.fillWidth: true
                text: root.title
                textFormat: Text.PlainText
                color: root.enabled ? (root.active ? Colors.selection.item.foreground : Colors.content.primary) : Colors.content.disabled
                font.family: Tokens.font.family.ui
                font.pixelSize: Tokens.font.size.body
                font.weight: Tokens.font.weight.medium
                wrapMode: Text.Wrap
            }
            MarqueeText {
                font.weight: Tokens.font.weight.regular
                Layout.fillWidth: true
                text: root.subtitle
                color: root.enabled ? Colors.content.secondary : Colors.content.disabled
                font.family: Tokens.font.family.ui
                font.pixelSize: Tokens.font.size.label
                maximumLineCount: 2
                wrapMode: Text.Wrap
            }
        }

        Icon {
            Layout.row: 0
            Layout.column: 2
            Layout.alignment: Qt.AlignRight
            icon: Icons.caretRight
            size: Tokens.icon.md
            color: root.enabled ? (root.active ? Colors.selection.item.foreground : Colors.content.primary) : Colors.content.disabled
        }

        Item {
            visible: !root.compact
            Layout.row: 0
            Layout.column: 1
            Layout.fillWidth: true
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
}

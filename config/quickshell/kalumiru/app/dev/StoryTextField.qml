pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Layouts
import qs.design.components as Ui
import qs.design.foundations

ColumnLayout {
    id: root

    required property string label
    property alias text: field.text
    signal textEdited(string value)

    Layout.fillWidth: true
    spacing: Tokens.space.xs

    Ui.SectionLabel {
        text: root.label
    }

    Controls.TextField {
        id: field

        font.weight: Typography.weight.regular
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        implicitHeight: 34
        leftPadding: Tokens.space.md
        rightPadding: Tokens.space.md
        color: Colors.content.primary
        selectionColor: Colors.selection.text.background
        selectedTextColor: Colors.selection.text.foreground
        font.family: Typography.family.ui
        font.pixelSize: Typography.size.body
        Accessible.name: root.label
        onTextEdited: root.textEdited(text)

        background: Rectangle {
            radius: Tokens.corner.sm
            color: Colors.surface.panel
            border.color: field.activeFocus ? Colors.focus.ring : Colors.border.subtle
            border.width: field.activeFocus ? Tokens.stroke.focus : Tokens.stroke.border
        }
    }
}

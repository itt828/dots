pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.design.components as Ui
import qs.design.foundations

Rectangle {
    id: root

    required property SearchSession session
    required property string placeholder

    function focusInput(): void {
        if (enabled)
            searchInput.forceActiveFocus();
    }

    radius: Tokens.corner.md
    color: Colors.surface.control
    border.color: searchInput.activeFocus ? Colors.focus.ring : Colors.border.control
    border.width: searchInput.activeFocus ? Tokens.stroke.focus : Tokens.stroke.border
    Behavior on border.color {
        Ui.ColorAnimation {}
    }

    RowLayout {
        id: inputRow

        anchors.fill: parent
        anchors.margins: Tokens.space.lg
        spacing: Tokens.space.base
        Ui.Icon {
            icon: Icons.search
            size: Tokens.icon.md
            color: Colors.content.secondary
        }
        TextInput {
            id: searchInput

            font.weight: Typography.weight.regular
            Layout.fillWidth: true
            Layout.fillHeight: true
            verticalAlignment: TextInput.AlignVCenter
            color: Colors.content.primary
            font.family: Typography.family.ui
            font.pixelSize: Typography.size.body
            selectionColor: Colors.selection.text.background
            selectedTextColor: Colors.selection.text.foreground
            text: root.session.query
            focus: true
            Window.onActiveChanged: if (Window.active)
                root.focusInput()
            onTextEdited: root.session.query = text
            onAccepted: if (!searchInput.inputMethodComposing)
                root.session.submit()
            Keys.onPressed: event => {
                if (searchInput.inputMethodComposing)
                    return;
                if (event.key === Qt.Key_Escape) {
                    root.session.closeRequested();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    root.session.moveSelection(1);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Up) {
                    root.session.moveSelection(-1);
                    event.accepted = true;
                } else if (event.modifiers & Qt.ControlModifier) {
                    const action = root.session.shortcuts[event.key];
                    if (action) {
                        action();
                        event.accepted = true;
                    }
                }
            }
        }
    }
    Text {
        font.weight: Typography.weight.regular
        anchors {
            left: parent.left
            leftMargin: inputRow.x + searchInput.x
            verticalCenter: parent.verticalCenter
        }
        visible: searchInput.text.length === 0
        text: root.placeholder
        color: Colors.content.secondary
        font.family: Typography.family.ui
        font.pixelSize: Typography.size.body
        z: 1
    }
}

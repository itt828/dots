pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.ui.theme
import qs.ui.widgets

Rectangle {
    id: root

    required property SearchSession session
    required property string placeholder

    function focusInput(): void {
        if (enabled)
            searchInput.forceActiveFocus();
    }

    radius: Theme.radius
    color: Theme.bgSecondary
    border.color: searchInput.activeFocus ? Theme.mustard800 : Theme.border
    border.width: 1
    Behavior on border.color {
        QsColorAnimation {}
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10
        QsIcon {
            icon: Icons.search
            size: 20
            color: Theme.textSecondary
        }
        TextInput {
            id: searchInput

            Layout.fillWidth: true
            Layout.fillHeight: true
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeBody
            selectionColor: Theme.mustard800
            selectedTextColor: Theme.surface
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
                    root.session.close();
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
        anchors {
            left: parent.left
            leftMargin: 45
            verticalCenter: parent.verticalCenter
        }
        visible: searchInput.text.length === 0
        text: root.placeholder
        color: Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeBody
        z: 1
    }
}

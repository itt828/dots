pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.ui.theme
import qs.ui.widgets

Rectangle {
    id: root

    required property Item keyboardInputHost
    required property bool panelShown
    readonly property var categoryShortcuts: ["all", "apps", "web", "files", "tools", "clipboard", "calc"]

    function focusInput(): void {
        if (SearchService.visible)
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
        id: searchInputRow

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

            parent: root.panelShown ? searchInputRow : root.keyboardInputHost
            Layout.fillWidth: true
            Layout.fillHeight: true
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeBody
            selectionColor: Theme.mustard800
            selectedTextColor: Theme.surface
            text: SearchService.query
            focus: true
            Window.onActiveChanged: if (Window.active)
                root.focusInput()
            onTextEdited: SearchService.query = text
            onAccepted: if (!searchInput.inputMethodComposing)
                SearchService.submit()
            Keys.onPressed: event => {
                if (searchInput.inputMethodComposing)
                    return;
                if (event.key === Qt.Key_Escape) {
                    SearchService.close();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    if (SearchService.results.length > 0)
                        SearchService.selectedIndex = (SearchService.selectedIndex + 1) % SearchService.results.length;
                    event.accepted = true;
                } else if (event.key === Qt.Key_Up) {
                    const count = SearchService.results.length;
                    if (count > 0)
                        SearchService.selectedIndex = (SearchService.selectedIndex + count - 1) % count;
                    event.accepted = true;
                } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_7 && (event.modifiers & Qt.ControlModifier)) {
                    SearchService.setCategory(root.categoryShortcuts[event.key - Qt.Key_1]);
                    event.accepted = true;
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
        text: "アプリ・ツール・ファイルを検索"
        color: Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeBody
        z: 1
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import qs.features.search

SearchSession {
    id: root

    defaultCategory: "clipboard"
    queryMethod: "clipboard.query"

    onActivated: item => {
        ClipboardService.copy(item.value);
        root.overlay.close();
    }

    readonly property Connections clipboardConnection: Connections {
        target: ClipboardService

        function onHistoryCleared(): void {
            root.refresh();
        }
    }
}

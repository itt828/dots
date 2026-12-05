pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.core
import qs.core.services
import qs.features.search

SearchSession {
    id: root

    defaultCategory: "clipboard"
    overlay: Overlays.clipboard

    onActivated: item => {
        ClipboardService.copy(item.value);
        root.close();
    }

    readonly property Connections clipboardConnection: Connections {
        target: ClipboardService

        function onHistoryCleared(): void {
            root.refresh();
        }
    }
}

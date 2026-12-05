pragma Singleton
import QtQuick
import qs.core

QtObject {
    id: root

    property bool selecting: false
    readonly property bool canStartSelection: !selecting && !_lensProcess.running

    function startSelection(): void {
        if (!canStartSelection)
            return;
        Overlays.close();
        selecting = true;
    }

    function finishSelection(geometry: string): void {
        if (!selecting)
            return;
        selecting = false;
        _lensProcess.execute(["tool", "lens", geometry]);
    }

    function cancelSelection(): void {
        selecting = false;
    }

    readonly property BackendProcess _lensProcess: BackendProcess {}
}

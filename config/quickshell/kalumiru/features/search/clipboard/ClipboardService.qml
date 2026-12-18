pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.core.backend

QtObject {
    id: root

    signal historyCleared

    function start(): void {
        for (const watcher of [_clipboardWatcher, _imageWatcher, _fileWatcher]) {
            if (!watcher.running)
                watcher.running = true;
        }
    }

    function copy(value: string): void {
        _copyProcess.execute(["clipboard", "copy", value]);
    }

    function clear(): void {
        _clearProcess.running = true;
    }

    readonly property BackendProcess _clipboardWatcher: Watcher { mime: "text" }
    readonly property BackendProcess _imageWatcher: Watcher { mime: "image" }
    readonly property BackendProcess _fileWatcher: Watcher { mime: "text/uri-list" }

    component Watcher: BackendProcess {
        required property string mime

        arguments: ["clipboard", "watch", mime]
        onExited: root._watchRestart.start()
    }

    readonly property Timer _watchRestart: Timer {
        interval: 3000
        onTriggered: root.start()
    }

    readonly property BackendProcess _clearProcess: BackendProcess {
        arguments: ["clipboard", "clear"]
        onExited: root.historyCleared()
    }

    readonly property BackendProcess _copyProcess: BackendProcess {}
}

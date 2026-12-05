pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.platform
import qs.features.search

SearchSession {
    id: root

    defaultCategory: "clipboard"
    overlay: "clipboard"

    onActivated: item => {
        root._copyProcess.execute(["clipboard", "copy", item.value]);
        root.close();
    }

    function clearHistory(): void {
        _clearClipboardProcess.running = true;
    }

    readonly property BackendProcess _clipboardWatcher: BackendProcess {
        running: true
        arguments: ["clipboard", "watch", "text"]
        onExited: root._watchRestart.start()
    }

    readonly property BackendProcess _imageWatcher: BackendProcess {
        running: true
        arguments: ["clipboard", "watch", "image"]
        onExited: root._watchRestart.start()
    }

    readonly property BackendProcess _fileWatcher: BackendProcess {
        running: true
        arguments: ["clipboard", "watch", "text/uri-list"]
        onExited: root._watchRestart.start()
    }

    readonly property Timer _watchRestart: Timer {
        interval: 3000
        onTriggered: {
            if (!root._clipboardWatcher.running)
                root._clipboardWatcher.running = true;
            if (!root._imageWatcher.running)
                root._imageWatcher.running = true;
            if (!root._fileWatcher.running)
                root._fileWatcher.running = true;
        }
    }

    readonly property BackendProcess _clearClipboardProcess: BackendProcess {
        arguments: ["clipboard", "clear"]
        onExited: root.refresh()
    }

    readonly property BackendProcess _copyProcess: BackendProcess {}
}

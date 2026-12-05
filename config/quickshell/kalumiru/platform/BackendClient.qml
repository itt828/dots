pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io

QtObject {
    id: root

    property bool ready: false
    property var desktopSnapshot: null
    property int _nextId: 0
    property var _callbacks: ({})
    signal eventReceived(string name, var value)

    function request(method: string, params: var, callback: var): bool {
        if (!ready) {
            if (callback)
                callback(null, "バックエンドに接続できません");
            return false;
        }
        const id = ++_nextId;
        if (callback)
            _callbacks[id] = callback;
        worker.write(JSON.stringify({ id, method, params }) + "\n");
        return true;
    }

    readonly property BackendProcess worker: BackendProcess {
        running: true
        stdinEnabled: true
        arguments: ["serve"]
        stdout: SplitParser {
            onRead: line => {
                let message;
                try {
                    message = JSON.parse(line);
                } catch (error) {
                    console.warn("Invalid backend message:", error);
                    return;
                }
                if (message.event) {
                    if (message.event === "desktop")
                        root.desktopSnapshot = message.value;
                    root.eventReceived(message.event, message.value);
                    if (message.event === "config")
                        root.ready = true;
                } else {
                    const callback = root._callbacks[message.id];
                    delete root._callbacks[message.id];
                    if (callback)
                        callback(message.result, message.error ?? "");
                }
            }
        }
        stderr: SplitParser {
            onRead: line => console.warn("Backend:", line)
        }
        onExited: {
            root.ready = false;
            root.desktopSnapshot = null;
            const callbacks = root._callbacks;
            root._callbacks = {};
            for (const callback of Object.values(callbacks))
                callback(null, "バックエンドとの接続が切れました");
            reconnect.restart();
        }
    }
    readonly property Timer reconnect: Timer {
        interval: 1000
        onTriggered: worker.running = true
    }
}

pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.core.backend

QtObject {
    id: root

    property var snapshot: null
    property string writeError: ""
    readonly property bool loaded: snapshot !== null
    readonly property string diagnostic: writeError || snapshot?.diagnostic || ""
    readonly property var targetScreens: get("bar.outputs") ?? []
    readonly property real motionScale: get("appearance.motion_scale") ?? 1
    readonly property bool debug: get("debug.enabled") ?? false
    readonly property bool lidClamshellMode: get("session.lid_behavior") === "clamshell"
    readonly property bool showMediaInfo: get("control_center.show_media") ?? true
    readonly property bool barMedia: get("bar.show_media") ?? true
    readonly property int notificationTimeout: get("notifications.toast_timeout_ms") ?? 8000
    readonly property bool notificationHistory: get("notifications.keep_history") ?? true

    function get(key: string): var {
        return snapshot?.values?.[key];
    }
    function source(key: string): string {
        return snapshot?.sources?.[key] ?? "";
    }
    function set(key: string, value: var): bool {
        return BackendClient.request("config.set", { key, value }, root.applyReply);
    }
    function reset(key: string): bool {
        return BackendClient.request("config.reset", { key }, root.applyReply);
    }
    function applyReply(value: var, error: string): void {
        writeError = error;
        if (value)
            snapshot = value;
    }
    readonly property Connections backendEvents: Connections {
        target: BackendClient
        function onEventReceived(name: string, value: var): void {
            if (name === "config")
                root.snapshot = value;
        }
    }
    Component.onCompleted: {
        if (BackendClient.ready)
            BackendClient.request("config.get", {}, root.applyReply);
    }
}

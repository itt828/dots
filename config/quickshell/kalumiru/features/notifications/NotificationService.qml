pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.app
import qs.platform

Item {
    id: root

    property ListModel history: ListModel {}
    property bool dnd: false
    readonly property bool panelVisible: OverlayRouter.active === "notifications"
    readonly property string visiblePanelOutput: panelVisible ? OverlayRouter.output : ""

    function preview(): void {
        sample.running = true;
    }

    Process {
        id: sample
        command: ["notify-send", "--app-name=kalumiru", "サンプル通知", "下のバーは通知が消えるまでの残り時間です。"]
    }

    function openFor(output: string): void {
        OverlayRouter.open("notifications", output, "", "");
    }

    function close(): void {
        OverlayRouter.close("notifications");
    }

    function toggleFor(output: string): void {
        if (panelVisible && (!output || output === visiblePanelOutput))
            close();
        else
            openFor(output);
    }

    readonly property alias server: serverInstance

    NotificationServer {
        id: serverInstance
        keepOnReload: false
        imageSupported: true
        actionsSupported: true

        onNotification: notification => {
            notification.tracked = true;
            if (SettingsService.notificationHistory && !notification.transient)
                root.history.insert(0, {
                    "notificationObj": notification,
                    "appName": notification.appName || "System",
                    "summary": notification.summary || "",
                    "body": notification.body || "",
                    "icon": notification.icon || "",
                    "appIcon": notification.appIcon || "",
                    "image": notification.image || ""
                });
            root.notificationReceived(notification);
        }
    }

    signal notificationReceived(var notification)

    function disposeIfUnstored(notification: var): void {
        if (!notification)
            return;
        for (let index = 0; index < history.count; index++) {
            if (history.get(index).notificationObj === notification)
                return;
        }
        notification.dismiss();
    }

    function dismiss(index) {
        if (index >= 0 && index < history.count) {
            var n = history.get(index).notificationObj;
            if (n && n.dismiss)
                n.dismiss();
            history.remove(index);
        }
    }

    function clearAll() {
        for (var i = 0; i < history.count; i++) {
            var n = history.get(i).notificationObj;
            if (n && n.dismiss)
                n.dismiss();
        }
        history.clear();
    }
}

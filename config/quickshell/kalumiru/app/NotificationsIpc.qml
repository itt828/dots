import Quickshell
import Quickshell.Io
import qs.features.controlCenter
import qs.features.notifications

Scope {
    IpcHandler {
        target: "notifications"
        function toggle(): void {
            ControlCenterService.close();
            NotificationService.toggleFor("");
        }
        function close(): void {
            NotificationService.close();
        }
    }
}

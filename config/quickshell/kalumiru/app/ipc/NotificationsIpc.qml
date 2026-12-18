import Quickshell
import Quickshell.Io
import qs.app

Scope {
    IpcHandler {
        target: "notifications"
        function toggle(): void {
            Overlays.notifications.toggle();
        }
        function close(): void {
            Overlays.notifications.close();
        }
    }
}

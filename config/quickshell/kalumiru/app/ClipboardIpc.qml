import Quickshell
import Quickshell.Io
import qs.core

Scope {
    IpcHandler {
        target: "clipboard"

        function open(): string {
            Overlays.clipboard.open();
            return Overlays.clipboard.visible ? "visible" : "hidden";
        }

        function close(): string {
            Overlays.clipboard.close();
            return Overlays.clipboard.visible ? "visible" : "hidden";
        }

        function toggle(): string {
            Overlays.clipboard.toggle();
            return Overlays.clipboard.visible ? "visible" : "hidden";
        }
    }
}

import Quickshell
import Quickshell.Io
import qs.core

Scope {
    IpcHandler {
        target: "control-center"

        function toggle(): string {
            Overlays.controlCenter.toggle();
            return Overlays.controlCenter.visible ? "visible" : "hidden";
        }

        function open(): string {
            Overlays.controlCenter.open();
            return Overlays.controlCenter.visible ? "visible" : "hidden";
        }

        function close(): string {
            Overlays.controlCenter.close();
            return Overlays.controlCenter.visible ? "visible" : "hidden";
        }
    }
}

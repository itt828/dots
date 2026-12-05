import Quickshell
import Quickshell.Io
import qs.core
import qs.core.services

Scope {
    IpcHandler {
        target: "search"

        function open(): string {
            Overlays.launcher.open();
            return Overlays.launcher.visible ? "visible" : "hidden";
        }

        function close(): string {
            Overlays.launcher.close();
            return Overlays.launcher.visible ? "visible" : "hidden";
        }

        function toggle(): string {
            Overlays.launcher.toggle();
            return Overlays.launcher.visible ? "visible" : "hidden";
        }

        function lens(): string {
            LensService.startSelection();
            return LensService.selecting ? "selecting" : "busy";
        }
    }
}

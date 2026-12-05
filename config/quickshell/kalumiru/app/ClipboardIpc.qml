import Quickshell
import Quickshell.Io
import qs.features.search.clipboard

Scope {
    IpcHandler {
        target: "clipboard"

        function open(): string {
            ClipboardHistoryService.open();
            return ClipboardHistoryService.visible ? "visible" : "hidden";
        }

        function close(): string {
            ClipboardHistoryService.close();
            return ClipboardHistoryService.visible ? "visible" : "hidden";
        }

        function toggle(): string {
            ClipboardHistoryService.toggle();
            return ClipboardHistoryService.visible ? "visible" : "hidden";
        }
    }
}

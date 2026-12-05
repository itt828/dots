import Quickshell
import Quickshell.Io
import qs.modules.search
import qs.services

Scope {
    SearchPopup {
        session: ClipboardHistoryService
        windowNamespace: "kalumiru:clipboard"
        placeholder: "クリップボード履歴を検索"
        emptyText: "クリップボード履歴がありません"
        footerActionText: "履歴を消去"
        onFooterActionTriggered: ClipboardHistoryService.clearHistory()
    }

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

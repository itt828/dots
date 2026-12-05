import Quickshell
import qs.features.search
Scope {
    SearchPopup {
        session: ClipboardHistoryService
        windowNamespace: "kalumiru:clipboard"
        placeholder: "クリップボード履歴を検索"
        emptyText: "クリップボード履歴がありません"
        footerActionText: "履歴を消去"
        onFooterActionTriggered: ClipboardHistoryService.clearHistory()
    }

}

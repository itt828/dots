import QtQuick
import qs.features.search

SearchPopup {
    id: root

    required property QtObject overlay

    session: ClipboardSession {
        overlay: root.overlay
    }
    windowNamespace: "kalumiru:clipboard"
    placeholder: "クリップボード履歴を検索"
    emptyText: "クリップボード履歴がありません"
    footerActionText: "履歴を消去"
    onFooterActionTriggered: ClipboardService.clear()
}

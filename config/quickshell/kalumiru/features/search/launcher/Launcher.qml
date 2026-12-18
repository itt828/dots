import QtQuick
import qs.features.search

SearchPopup {
    id: root

    required property QtObject overlay
    readonly property var scopes: session.scopes
    signal toolRequested(string action, string output)

    session: LauncherSession {
        overlay: root.overlay
        onToolRequested: (action, output) => root.toolRequested(action, output)
    }
    windowNamespace: "kalumiru:search"
    placeholder: "アプリ・ツールを検索"
    emptyText: "登録済みのアプリ・ツールがありません"
}

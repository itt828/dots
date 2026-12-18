pragma ComponentBehavior: Bound
import QtQuick
import qs.core.backend
import qs.features.search

SearchSession {
    id: root

    signal toolRequested(string action, string output)

    defaultCategory: "all"
    queryMethod: "launcher.query"
    refreshOn: ["applications", "config"]
    scopes: [
        {
            key: "all",
            label: "すべて",
            prefix: ""
        },
        {
            key: "apps",
            label: "アプリ",
            prefix: "/a"
        },
        {
            key: "tools",
            label: "ツール",
            prefix: "/t"
        },
        {
            key: "web",
            label: "Web",
            prefix: "/w"
        }
    ]

    shortcuts: ({
            [Qt.Key_1]: () => root.setCategory("all"),
            [Qt.Key_2]: () => root.setCategory("apps"),
            [Qt.Key_3]: () => root.setCategory("web"),
            [Qt.Key_5]: () => root.setCategory("tools")
        })

    onActivated: item => root.launchResult(item)
    onSubmittedWithoutResult: if (root.category === "web" && root.parsed.text)
        root.searchWeb(root.parsed.text)

    function searchWeb(value: string): void {
        _actionProcess.arguments = ["open", "https://www.google.com/search?q=" + encodeURIComponent(value)];
        _actionProcess.running = true;
        overlay.close();
    }

    function launchResult(item: var): void {
        if (item.kind === "scope") {
            setCategory(item.value);
            return;
        }
        if (item.kind === "web") {
            searchWeb(item.value);
            return;
        }
        if (item.kind === "app") {
            _actionProcess.execute(["launch", item.value]);
            overlay.close();
            return;
        }
        if (item.kind === "tool" || item.kind === "lens")
            toolRequested(item.value, focusedOutputName);
    }

    readonly property BackendProcess _actionProcess: BackendProcess {}
}

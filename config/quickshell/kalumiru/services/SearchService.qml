pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick

SearchSession {
    id: root

    defaultCategory: "all"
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

    onOpening: ClipboardHistoryService.close()
    onActivated: item => root.launchResult(item)
    onSubmittedWithoutResult: if (root.category === "web" && root.parsed.text)
        root.searchWeb(root.parsed.text)

    function searchWeb(value: string): void {
        _actionProcess.arguments = ["open", "https://www.google.com/search?q=" + encodeURIComponent(value)];
        _actionProcess.running = true;
        close();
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
        if (item.kind === "lens" || (item.kind === "tool" && item.value === "lens")) {
            launchLens();
            return;
        }
        if (item.kind === "app") {
            _actionProcess.arguments = ["launch", item.value];
            _actionProcess.running = true;
            close();
            return;
        }
        if (item.kind === "tool") {
            const pages = {
                "control-center": 0,
                calendar: 1,
                monitor: 2,
                focus: 3,
                audio: 4,
                network: 5,
                bluetooth: 6,
                settings: 7
            };
            if (item.value in pages || item.value === "notifications" || item.value === "record") {
                const output = focusedOutputName;
                close();
                if (item.value === "notifications") {
                    ControlCenterService.visible = false;
                    NotificationService.openFor(output);
                } else if (item.value === "record") {
                    RecorderService.toggle(output);
                } else {
                    ControlCenterService.openPage(pages[item.value], output);
                }
                return;
            }
            if (item.value === "qr")
                ControlCenterService.startQrSelection();
            else if (item.value === "color")
                ControlCenterService.pickColor();
            else if (item.value === "lock")
                PowerService.lock();
            else if (item.value === "suspend")
                PowerService.suspend();
            else if (item.value === "screenshot")
                _actionProcess.arguments = ["niri", "screenshot"];
            else
                return;
            if (item.value !== "screenshot") {
                close();
                return;
            }
        } else
            return;
        _actionProcess.running = true;
        close();
    }

    function launchLens(): void {
        if (LensService.canStartSelection) {
            ClipboardHistoryService.close();
            close();
            LensService.startSelection();
        }
    }

    readonly property BackendProcess _actionProcess: BackendProcess {}
}

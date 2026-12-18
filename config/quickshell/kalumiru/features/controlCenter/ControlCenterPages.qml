pragma Singleton
import QtQuick

QtObject {
    readonly property var entries: [
        { key: "home", tabLabel: "概要" },
        { key: "calendar" },
        { key: "monitor" },
        { key: "focus" },
        { key: "network", tabLabel: "ネットワーク" },
        { key: "bluetooth", tabLabel: "Bluetooth" },
        { key: "audio", tabLabel: "音声" },
        { key: "settings", tabLabel: "設定" }
    ]

    function indexOf(page: string): int {
        return entries.findIndex(entry => entry.key === page);
    }
}

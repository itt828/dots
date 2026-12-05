import QtQuick
import Quickshell
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Ui.Button {
    text: clock.date.toLocaleString(Qt.locale("ja_JP"), "M月d日（ddd） HH:mm")
    variant: Ui.Button.Ghost
    horizontalPadding: Tokens.space.md
    toolTip: "カレンダー"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}

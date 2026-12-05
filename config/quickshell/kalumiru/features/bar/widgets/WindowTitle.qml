import QtQuick
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Ui.MarqueeText {
    font.weight: Tokens.font.weight.regular
    required property var windowService

    visible: text !== ""
    text: windowService.focusedWindowTitle
    color: Colors.content.secondary
    font.family: Tokens.font.family.ui
    font.pixelSize: Tokens.font.size.body
}

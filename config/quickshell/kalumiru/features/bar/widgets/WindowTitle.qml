import QtQuick
import qs.ui.foundations
import qs.ui.components as Ui

Ui.MarqueeText {
    font.weight: Tokens.font.weight.regular
    required property var windowService

    visible: text !== ""
    text: windowService.focusedWindowTitle
    color: Colors.content.secondary
    font.family: Tokens.font.family.ui
    font.pixelSize: Tokens.font.size.body
}

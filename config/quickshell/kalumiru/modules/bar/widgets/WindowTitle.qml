import QtQuick
import qs.ui.widgets
import qs.ui.theme

QsMarqueeText {
    font.weight: Tokens.font.weight.regular
    required property var windowService

    visible: text !== ""
    text: windowService.focusedWindowTitle
    color: Colors.content.secondary
    font.family: Tokens.font.family.ui
    font.pixelSize: Tokens.font.size.body
}

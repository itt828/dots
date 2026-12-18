import QtQuick
import qs.design.components as Ui
import qs.design.foundations

Ui.MarqueeText {
    font.weight: Typography.weight.regular
    required property var windowService

    visible: text !== ""
    text: windowService.focusedWindowTitle
    color: Colors.content.secondary
    font.family: Typography.family.ui
    font.pixelSize: Typography.size.body
}

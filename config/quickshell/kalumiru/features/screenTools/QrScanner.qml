import QtQuick
import qs.design.components as Ui
import qs.design.foundations

Ui.RegionSelector {
    active: ScreenTools.qrSelecting
    prompt: "QRコードをドラッグで囲む • 右クリックでキャンセル"
    promptFont: Typography.bodyBold
    dimOpacity: 0.2
    selectionOpacity: 0.13
    selectionBorderWidth: Tokens.stroke.selection
    onSelected: geometry => ScreenTools.finishQrSelection(geometry)
    onCanceled: ScreenTools.cancelQrSelection()
}

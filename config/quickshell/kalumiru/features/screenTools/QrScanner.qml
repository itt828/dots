import QtQuick
import qs.ui.foundations
import qs.ui.components as Ui

Ui.RegionSelector {
    active: ScreenTools.qrSelecting
    prompt: "QRコードをドラッグで囲む • 右クリックでキャンセル"
    promptFont: Tokens.font.bodyBold
    dimOpacity: 0.2
    selectionOpacity: 0.13
    selectionBorderWidth: Tokens.stroke.selection
    onSelected: geometry => ScreenTools.finishQrSelection(geometry)
    onCanceled: ScreenTools.cancelQrSelection()
}

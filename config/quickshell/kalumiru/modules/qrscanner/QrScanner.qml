import QtQuick
import qs.services
import qs.ui.theme
import qs.ui.widgets

RegionSelector {
    active: ControlCenterService.qrSelecting
    prompt: "QRコードをドラッグで囲む • 右クリックでキャンセル"
    promptFont: Tokens.font.bodyBold
    dimOpacity: 0.2
    selectionOpacity: 0.13
    selectionBorderWidth: Tokens.stroke.selection
    onSelected: geometry => ControlCenterService.finishQrSelection(geometry)
    onCanceled: ControlCenterService.cancelQrSelection()
}

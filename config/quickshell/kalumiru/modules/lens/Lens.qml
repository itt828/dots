import QtQuick
import qs.services
import qs.ui.theme
import qs.ui.widgets

RegionSelector {
    active: LensService.selecting
    prompt: "Google Lens: 範囲をドラッグ • 右クリックでキャンセル"
    promptFont: Qt.font({
        family: Theme.fontFamily,
        pixelSize: Theme.fontSizeBody
    })
    dimOpacity: 0.4
    selectionOpacity: 0.2
    selectionBorderWidth: 3
    onSelected: geometry => LensService.finishSelection(geometry)
    onCanceled: LensService.cancelSelection()
}

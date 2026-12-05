import QtQuick
import qs.core.services
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Ui.RegionSelector {
    active: LensService.selecting
    prompt: "Google Lens: 範囲をドラッグ • 右クリックでキャンセル"
    promptFont: Tokens.font.body
    dimOpacity: 0.4
    selectionOpacity: 0.2
    selectionBorderWidth: Tokens.stroke.selectionEmphasis
    onSelected: geometry => LensService.finishSelection(geometry)
    onCanceled: LensService.cancelSelection()
}

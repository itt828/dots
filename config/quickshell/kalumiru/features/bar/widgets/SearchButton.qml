import qs.core
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Ui.Button {
    required property string outputName

    icon: Icons.search
    variant: Ui.Button.Ghost
    toolTip: "検索 · Super+D"
    onClicked: Overlays.launcher.toggle(outputName)
}

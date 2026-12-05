import qs.core
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Ui.Button {
    id: root

    required property string outputName

    icon: Icons.power
    variant: Ui.Button.Ghost
    toolTip: "電源"
    onClicked: Overlays.powerMenu.toggle(outputName, { anchor: root })
}

import qs.ui.foundations
import qs.ui.components as Ui

Ui.Button {
    id: root

    required property var powerService
    required property string outputName

    icon: Icons.power
    variant: Ui.Button.Ghost
    toolTip: "電源"
    onClicked: powerService.toggleAt(outputName, root)
}

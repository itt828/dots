import QtQuick
import qs.core.ui.foundations
import qs.core.ui.components as Ui
Item {
    id: root
    implicitWidth: display.implicitWidth
    implicitHeight: display.implicitHeight
    width: implicitWidth
    height: implicitHeight

    required property var cpuService

    Ui.BarValue {
        id: display
        value: cpuService.usage
        iconName: Icons.cpu
        showLabel: true
        labelText: cpuService.label
    }
}

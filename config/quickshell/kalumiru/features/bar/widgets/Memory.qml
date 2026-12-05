import QtQuick
import qs.ui.foundations
import qs.ui.components as Ui
Item {
    id: root
    implicitWidth: display.implicitWidth
    implicitHeight: display.implicitHeight
    width: implicitWidth
    height: implicitHeight

    required property var memoryService

    Ui.BarValue {
        id: display
        value: memoryService.usage
        iconName: Icons.ram
        showLabel: true
        labelText: memoryService.label
    }
}

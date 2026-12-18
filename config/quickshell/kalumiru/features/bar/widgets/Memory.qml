import QtQuick
import qs.design.foundations

Item {
    id: root
    implicitWidth: display.implicitWidth
    implicitHeight: display.implicitHeight
    width: implicitWidth
    height: implicitHeight

    required property var memoryService

    BarValue {
        id: display
        value: memoryService.usage
        iconName: Icons.ram
        showLabel: true
        labelText: memoryService.label
    }
}

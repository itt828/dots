import QtQuick
import qs.design.foundations

Item {
    id: root
    implicitWidth: display.implicitWidth
    implicitHeight: display.implicitHeight
    width: implicitWidth
    height: implicitHeight

    required property var cpuService

    BarValue {
        id: display
        value: cpuService.usage
        iconName: Icons.cpu
        showLabel: true
        labelText: cpuService.label
    }
}

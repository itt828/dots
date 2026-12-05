import QtQuick
import Quickshell.Services.UPower
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Row {
    id: root
    spacing: Tokens.space.base

    Repeater {
        model: UPower.devices

        delegate: Rectangle {
            visible: modelData.type === UPowerDeviceType.Battery && modelData.isPresent

            color: (modelData.percentage < 0.2 && modelData.state !== UPowerDeviceState.Charging) ? Colors.status.warning.background : "transparent"
            radius: Tokens.corner.md

            implicitWidth: display.implicitWidth + 16
            implicitHeight: 36
            width: implicitWidth
            height: implicitHeight

            HoverHandler {
                id: batteryHover
            }

            Ui.HoverBackground {
                hovered: batteryHover.hovered
            }

            Ui.IconLabel {
                id: display
                hoverBackground: false
                hovered: batteryHover.hovered
                anchors.centerIn: parent

                icon: {
                    if (modelData.state === UPowerDeviceState.Charging)
                        return Icons.batteryCharging;
                    if (modelData.percentage > 0.9)
                        return Icons.batteryFull;
                    if (modelData.percentage > 0.7)
                        return Icons.batteryHigh;
                    if (modelData.percentage > 0.3)
                        return Icons.batteryMedium;
                    return Icons.batteryLow;
                }

                text: Math.round(modelData.percentage * 100) + "%"
                color: {
                    if (modelData.state === UPowerDeviceState.Charging)
                        return Colors.status.success.foreground;
                    if (modelData.percentage < 0.2)
                        return Colors.status.warning.foreground;
                    return Colors.content.primary;
                }
            }
        }
    }
}

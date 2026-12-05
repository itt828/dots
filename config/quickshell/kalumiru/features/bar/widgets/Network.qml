import QtQuick
import qs.core.ui.foundations
import qs.core
import qs.core.ui.components as Ui

Rectangle {
    id: root
    implicitWidth: display.implicitWidth + 16
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    radius: Tokens.corner.md
    color: "transparent"
    scale: area.pressed ? 0.96 : 1
    Behavior on scale {
        Ui.NumberAnimation {
            duration: Tokens.motion.fast
        }
    }

    required property string outputName
    required property var networkService
    property bool showLabel: true

    HoverHandler {
        id: statusHover
    }

    Ui.HoverBackground {
        hovered: statusHover.hovered
    }

    Ui.IconLabel {
        id: display
        hoverBackground: false
        hovered: statusHover.hovered
        anchors.centerIn: parent
        maximumTextWidth: 92
        text: {
            if (!root.showLabel)
                return "";
            if (networkService.isConnected)
                return networkService.connectionName;
            if (!networkService.isWifiEnabled)
                return "Wi-Fi オフ";
            return "未接続";
        }

        icon: {
            if (networkService.isConnected) {
                if (networkService.isWired)
                    return Icons.network;

                if (networkService.isWifi) {
                    var signal = networkService.signalStrength;
                    if (signal > 80)
                        return Icons.wifiHigh;
                    if (signal > 50)
                        return Icons.wifiMedium;
                    if (signal > 20)
                        return Icons.wifiLow;
                    return Icons.wifiNone;
                }

                return Icons.network;
            }

            if (!networkService.isWifiEnabled)
                return Icons.wifiSlash;
            return Icons.wifiX;
        }

        color: networkService.isConnected ? Colors.content.primary : Colors.content.secondary
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Overlays.controlCenter.open(root.outputName, { page: "network" })
    }
}

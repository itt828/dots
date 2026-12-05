pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.app
import qs.ui.foundations
import qs.ui.components as Ui

Scope {
    id: root

    required property var popupTriggerRegion

    Variants {
        model: Quickshell.screens

        Ui.OverlayWindow {
            id: powerMenuWindow
            required property var modelData
            screen: modelData
            WlrLayershell.namespace: "kalumiru:power-menu"
            WlrLayershell.keyboardFocus: popupActive ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            popupSurface: menuContent
            popupActive: OverlayRouter.shown("power-menu", modelData.name)
            passthroughRegion: root.popupTriggerRegion(powerMenuWindow.screen)
            onDismissed: PowerService.close()

            Ui.PopupSurface {
                id: menuContent
                readonly property int inset: Tokens.layout.barInset
                readonly property real lowerY: Math.max(Tokens.layout.barHeight + inset, PowerService.lowerAnchor.y + inset)
                readonly property bool opensAbove: lowerY + height + inset > powerMenuWindow.modelData.height

                shown: powerMenuWindow.popupActive
                transformOrigin: opensAbove ? Item.BottomRight : Item.TopRight
                entryX: 0
                entryY: opensAbove ? 10 : -10
                x: Math.max(inset, Math.min(PowerService.lowerAnchor.x - width, powerMenuWindow.modelData.width - width - inset))
                y: opensAbove ? Math.max(inset, PowerService.upperAnchor.y - height - inset) : lowerY
                width: Math.min(180, powerMenuWindow.modelData.width - 2 * inset)
                height: contentCol.implicitHeight + 20
                focus: shown
                Keys.onEscapePressed: PowerService.close()

                color: Colors.withAlpha(Colors.surface.floating, Tokens.material.floatingOpacity)
                radius: Tokens.corner.lg
                border.color: Colors.withAlpha(Colors.border.subtle, Tokens.material.floatingBorderOpacity)
                border.width: Tokens.stroke.border

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                }

                ColumnLayout {
                    id: contentCol
                    anchors.fill: parent
                    anchors.margins: Tokens.space.base
                    spacing: Tokens.space.xxs

                    Ui.PowerOption {
                        text: "Lock"
                        icon: Icons.lock
                        onClicked: {
                            PowerService.close();
                            PowerService.lock();
                        }
                    }

                    Ui.PowerOption {
                        text: "Shutdown"
                        icon: Icons.power
                        onClicked: PowerService.powerOff()
                    }

                    Ui.PowerOption {
                        text: "Reboot"
                        icon: Icons.power
                        onClicked: PowerService.reboot()
                    }

                    Ui.PowerOption {
                        text: "Suspend"
                        icon: Icons.power
                        onClicked: PowerService.suspend()
                    }

                    Ui.PowerOption {
                        text: "Exit"
                        icon: Icons.power
                        onClicked: PowerService.logout()
                    }
                }
            }
        }
    }
}

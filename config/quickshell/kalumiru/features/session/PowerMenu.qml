pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.core
import qs.core.services
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Scope {
    id: root

    required property var popupTriggerRegion

    Variants {
        model: Quickshell.screens

        Ui.OverlayWindow {
            id: powerMenuWindow
            required property var modelData
            property point upperAnchor: Qt.point(modelData.width, 0)
            property point lowerAnchor: Qt.point(modelData.width, Tokens.layout.barHeight)

            screen: modelData
            WlrLayershell.namespace: "kalumiru:power-menu"
            WlrLayershell.keyboardFocus: popupActive ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            popupSurface: menuContent
            popupActive: Overlays.powerMenu.shown(modelData.name)
            passthroughRegion: root.popupTriggerRegion(powerMenuWindow.screen)
            onDismissed: Overlays.powerMenu.close()
            onPopupActiveChanged: {
                if (!popupActive)
                    return;
                const anchor = Overlays.powerMenu.options.anchor;
                upperAnchor = anchor ? anchor.mapToItem(null, anchor.width, 0) : Qt.point(modelData.width, 0);
                lowerAnchor = anchor ? anchor.mapToItem(null, anchor.width, anchor.height) : Qt.point(modelData.width, Tokens.layout.barHeight);
            }

            Ui.PopupSurface {
                id: menuContent
                readonly property int inset: Tokens.layout.barInset
                readonly property real lowerY: Math.max(Tokens.layout.barHeight + inset, powerMenuWindow.lowerAnchor.y + inset)
                readonly property bool opensAbove: lowerY + height + inset > powerMenuWindow.modelData.height

                shown: powerMenuWindow.popupActive
                transformOrigin: opensAbove ? Item.BottomRight : Item.TopRight
                entryX: 0
                entryY: opensAbove ? 10 : -10
                x: Math.max(inset, Math.min(powerMenuWindow.lowerAnchor.x - width, powerMenuWindow.modelData.width - width - inset))
                y: opensAbove ? Math.max(inset, powerMenuWindow.upperAnchor.y - height - inset) : lowerY
                width: Math.min(180, powerMenuWindow.modelData.width - 2 * inset)
                height: contentCol.implicitHeight + 20
                focus: shown
                Keys.onEscapePressed: Overlays.powerMenu.close()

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
                        onClicked: SessionService.lock()
                    }

                    Ui.PowerOption {
                        text: "Shutdown"
                        icon: Icons.power
                        onClicked: {
                            Overlays.powerMenu.close();
                            SessionService.powerOff();
                        }
                    }

                    Ui.PowerOption {
                        text: "Reboot"
                        icon: Icons.power
                        onClicked: {
                            Overlays.powerMenu.close();
                            SessionService.reboot();
                        }
                    }

                    Ui.PowerOption {
                        text: "Suspend"
                        icon: Icons.power
                        onClicked: SessionService.suspend()
                    }

                    Ui.PowerOption {
                        text: "Exit"
                        icon: Icons.power
                        onClicked: {
                            Overlays.powerMenu.close();
                            SessionService.logout();
                        }
                    }
                }
            }
        }
    }
}

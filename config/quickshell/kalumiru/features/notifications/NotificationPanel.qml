import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.app
import qs.ui.foundations
import qs.ui.components as Ui

Scope {
    id: root

    required property var popupTriggerRegion

    Variants {
        model: Quickshell.screens
        Ui.OverlayWindow {
            id: window
            required property var modelData
            screen: modelData
            WlrLayershell.namespace: "kalumiru:notifications"
            WlrLayershell.keyboardFocus: popupActive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            popupSurface: notificationContent
            popupActive: OverlayRouter.shown("notifications", modelData.name)
            passthroughRegion: root.popupTriggerRegion(window.screen)
            onDismissed: NotificationService.close()

            Ui.PopupSurface {
                id: notificationContent
                shown: window.popupActive
                anchors {
                    top: parent.top
                    right: parent.right
                    topMargin: Tokens.layout.panelTop
                    rightMargin: Tokens.layout.panelInset
                }
                width: Math.max(1, Math.min(Tokens.layout.panelWidth, window.modelData.width - 2 * Tokens.layout.panelInset))
                height: Math.max(1, Math.min(window.modelData.height - anchors.topMargin - 16, 162 + NotificationService.history.count * 100))
                color: Colors.withAlpha(Colors.surface.floating, Tokens.material.floatingOpacity)
                radius: Tokens.corner.xxl
                border.color: Colors.withAlpha(Colors.border.subtle, Tokens.material.floatingBorderOpacity)
                border.width: Tokens.stroke.border
                Behavior on height {
                    enabled: notificationContent.shown && notificationContent.progress >= 0.99
                    Ui.NumberAnimation {}
                }
                focus: shown
                Keys.onEscapePressed: NotificationService.close()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                }
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Tokens.space.xl
                    spacing: Tokens.space.lg
                    RowLayout {
                        Layout.fillWidth: true
                        ColumnLayout {
                            Text {
                                text: "通知"
                                color: Colors.content.primary
                                font.family: Tokens.font.family.ui
                                font.pixelSize: Tokens.font.size.title
                                font.weight: Tokens.font.weight.bold
                            }
                            Text {
                                font.pixelSize: Tokens.font.size.body
                                font.weight: Tokens.font.weight.regular
                                text: NotificationService.history.count + " 件の通知"
                                color: Colors.content.secondary
                                font.family: Tokens.font.family.ui
                            }
                        }
                        Item {
                            Layout.fillWidth: true
                        }
                        Ui.Button {
                            icon: Icons.settings
                            toolTip: "通知設定"
                            onClicked: Actions.trigger("control-center.settings", window.modelData.name, "notifications")
                        }
                        Ui.Button {
                            text: "閉じる"
                            onClicked: NotificationService.close()
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Ui.IconLabel {
                            Layout.fillWidth: true
                            icon: NotificationService.dnd ? Icons.bellSlash : Icons.bell
                            text: "おやすみモード"
                        }
                        Ui.Switch {
                            checked: NotificationService.dnd
                            Accessible.name: "おやすみモード"
                            onToggled: checked => NotificationService.dnd = checked
                        }
                    }
                    NotificationHistory {
                        notificationService: NotificationService
                    }
                }
            }
        }
    }
}

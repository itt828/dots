import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.design.components as Ui
import qs.design.foundations

Scope {
    id: root

    required property QtObject overlay
    required property var popupTriggerRegion

    signal settingsRequested(string output)

    Variants {
        model: Quickshell.screens
        Ui.OverlayWindow {
            id: window
            required property var modelData
            screen: modelData
            WlrLayershell.namespace: "kalumiru:notifications"
            WlrLayershell.keyboardFocus: popupActive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            popupSurface: notificationContent
            popupActive: root.overlay.shown(modelData.name)
            passthroughRegion: root.popupTriggerRegion(window.screen)
            onDismissed: root.overlay.close()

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
                Keys.onEscapePressed: root.overlay.close()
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
                                font.family: Typography.family.ui
                                font.pixelSize: Typography.size.title
                                font.weight: Typography.weight.bold
                            }
                            Text {
                                font.pixelSize: Typography.size.body
                                font.weight: Typography.weight.regular
                                text: NotificationService.history.count + " 件の通知"
                                color: Colors.content.secondary
                                font.family: Typography.family.ui
                            }
                        }
                        Item {
                            Layout.fillWidth: true
                        }
                        Ui.Button {
                            icon: Icons.settings
                            toolTip: "通知設定"
                            onClicked: root.settingsRequested(window.modelData.name)
                        }
                        Ui.Button {
                            text: "閉じる"
                            onClicked: root.overlay.close()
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

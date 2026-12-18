pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.design.components as Ui
import qs.design.foundations

Rectangle {
    id: root
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumHeight: 60
    color: "transparent"
    radius: Tokens.corner.lg
    border.color: Colors.border.control
    border.width: 0
    clip: true

    required property var notificationService

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 0
        spacing: Tokens.space.base

        RowLayout {
            Layout.fillWidth: true
            Text {
                font.family: Typography.family.ui
                text: "履歴  ·  " + root.notificationService.history.count
                color: Colors.content.primary
                font.pixelSize: Typography.size.subtitle
                font.weight: Typography.weight.semibold
                Layout.fillWidth: true
            }
            Ui.Button {
                text: "すべて消去"
                visible: root.notificationService.history.count > 0
                onClicked: root.notificationService.clearAll()
            }
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: Tokens.space.md
            model: root.notificationService.history
            add: Transition {
                Ui.NumberAnimation {
                    property: "opacity"
                    from: 0
                    to: 1
                }
            }
            remove: Transition {
                Ui.NumberAnimation {
                    property: "opacity"
                    to: 0
                    duration: Motion.exit
                }
            }
            displaced: Transition {
                Ui.NumberAnimation {
                    properties: "x,y"
                }
            }

            delegate: NotificationPopup {
                required property var model
                required property int index
                width: list.width
                notification: model.notificationObj
                appName: model.appName
                summary: model.summary
                body: model.body
                appIconSource: model.appIcon
                iconSource: model.icon
                imageSource: model.image
                isPopup: false // Full view in history

                onClosed: root.notificationService.dismiss(index)
            }

            Text {
                font.pixelSize: Typography.size.body
                font.weight: Typography.weight.regular
                font.family: Typography.family.ui
                anchors.centerIn: parent
                text: "新しい通知はありません"
                visible: list.count === 0
                color: Colors.content.secondary
            }
        }
    }
}

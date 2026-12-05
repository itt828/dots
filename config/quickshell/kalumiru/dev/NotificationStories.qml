pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Layouts
import qs.features.notifications as NotificationUi
import qs.ui.foundations
import qs.ui.components as Ui
import qs.features.notifications

Ui.PanelCard {
    id: root

    required property bool previewActive
    property bool popupShown: true
    property bool autoDismiss: false
    property bool actionInvoked: false

    padding: Tokens.space.lg
    spacing: Tokens.space.lg

    function showPopup(): void {
        actionInvoked = false;
        popup.remaining = popup.duration;
        popupShown = true;
    }

    QtObject {
        id: demo

        readonly property string appName: appNameField.text
        readonly property string summary: titleField.text
        readonly property string body: bodyField.text
        readonly property int expireTimeout: root.autoDismiss ? 5000 : 0
        readonly property var actions: demoAction.text ? [demoAction] : []
    }

    QtObject {
        id: demoAction

        readonly property string text: actionField.text

        function invoke(): void {
            root.actionInvoked = true;
        }
    }

    Ui.SectionLabel {
        text: "NotificationPopup"
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: popup.implicitHeight + 32
        radius: Tokens.corner.md
        color: Colors.surface.panel
        clip: true

        Ui.SectionLabel {
            anchors.centerIn: parent
            visible: !popup.visible
            text: root.actionInvoked ? "アクションを実行しました" : "通知は閉じています"
        }

        Ui.WindowShadow {
            surface: popup
            preset: Tokens.shadow.toast
        }

        NotificationUi.NotificationPopup {
            id: popup

            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: Tokens.space.lg
            width: Math.max(1, Math.min(382, parent.width - 24))
            notification: demo
            shown: root.previewActive && root.visible && root.popupShown
            onClosed: root.popupShown = false
        }
    }

    Flow {
        Layout.fillWidth: true
        spacing: Tokens.space.md

        Ui.Button {
            text: "再表示"
            variant: Ui.Button.Primary
            onClicked: root.showPopup()
        }

        Ui.Button {
            text: "5秒で自動消去"
            checkable: true
            highlighted: root.autoDismiss
            onClicked: {
                root.autoDismiss = !root.autoDismiss;
                root.showPopup();
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: width >= 440 ? Tokens.stroke.focus : Tokens.stroke.border
        columnSpacing: Tokens.space.base
        rowSpacing: Tokens.space.md

        StoryTextField {
            id: appNameField

            label: "アプリ名"
            text: "kalumiru"
        }

        StoryTextField {
            id: titleField

            label: "通知タイトル"
            text: "更新が完了しました"
        }
    }

    Ui.SectionLabel {
        text: "通知本文"
    }

    Controls.ScrollView {
        Layout.fillWidth: true
        Layout.preferredHeight: 76
        contentWidth: availableWidth
        Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff

        Controls.TextArea {
            id: bodyField

            text: "コンポーネントのプレビューを更新しました。\n自動消去を有効にすると、通知にマウスを重ねてカウントダウンを一時停止できます。"
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.Wrap
            padding: Tokens.space.md
            color: Colors.content.primary
            selectionColor: Colors.selection.text.background
            selectedTextColor: Colors.selection.text.foreground
            font.family: Tokens.font.family.ui
            font.pixelSize: Tokens.font.size.body
            Accessible.name: "通知本文"

            background: Rectangle {
                radius: Tokens.corner.sm
                color: Colors.surface.panel
                border.color: bodyField.activeFocus ? Colors.focus.ring : Colors.border.subtle
                border.width: bodyField.activeFocus ? Tokens.stroke.focus : Tokens.stroke.border
            }
        }
    }

    StoryTextField {
        id: actionField

        label: "アクションのラベル（空欄で非表示）"
        text: "開く"
    }
}

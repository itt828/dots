import QtQuick
import QtQuick.Layouts
import qs.core.settings
import qs.design.components as Ui
import qs.design.foundations

ColumnLayout {
    spacing: Tokens.space.sm

    Text {
        font.pixelSize: Typography.size.body
        text: "蓋を閉じたとき"
        color: Colors.content.primary
        font.family: Typography.family.ui
        font.weight: Typography.weight.bold
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: lidRow.implicitHeight + 24
        radius: Tokens.corner.md
        color: Colors.surface.panel

        RowLayout {
            id: lidRow
            anchors.fill: parent
            anchors.margins: Tokens.space.lg
            spacing: Tokens.space.base

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.xxs

                Text {
                    font.pixelSize: Typography.size.body
                    font.weight: Typography.weight.regular
                    Layout.fillWidth: true
                    text: "クラムシェルモード"
                    color: Colors.content.primary
                    font.family: Typography.family.ui
                    wrapMode: Text.Wrap
                }

                Text {
                    font.weight: Typography.weight.regular
                    Layout.fillWidth: true
                    text: "有効な外部画面をすべて点灯して作業を続ける"
                    color: Colors.content.secondary
                    font.family: Typography.family.ui
                    font.pixelSize: Typography.size.label
                    wrapMode: Text.Wrap
                }
            }

            Ui.Switch {
                checked: SettingsService.lidClamshellMode
                Accessible.role: Accessible.CheckBox
                Accessible.name: "クラムシェルモード"
                Accessible.checkable: true
                Accessible.checked: checked
                Accessible.onToggleAction: toggle()
                onToggled: checked => SettingsService.set("session.lid_behavior", checked ? "clamshell" : "suspend")
            }
        }
    }

    Text {
        font.weight: Typography.weight.regular
        Layout.fillWidth: true
        text: "外部画面がないとき、またはオフのときはロックしてサスペンドします。"
        color: Colors.content.secondary
        font.family: Typography.family.ui
        font.pixelSize: Typography.size.label
        wrapMode: Text.Wrap
    }
}

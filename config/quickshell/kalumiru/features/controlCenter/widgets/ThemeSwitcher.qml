pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.core.settings
import qs.design.components as Ui
import qs.design.foundations

ColumnLayout {
    spacing: Tokens.space.base

    Text {
        text: "表示モード"
        color: Colors.content.primary
        font.family: Typography.family.ui
        font.weight: Typography.weight.bold
        font.pixelSize: Typography.size.body
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.sm

        Repeater {
            model: ThemeService.availableModes

            delegate: Ui.Button {
                required property string modelData

                Layout.fillWidth: true
                text: ({
                        light: "ライト",
                        dark: "ダーク",
                        schedule: "自動"
                    })[modelData]
                toolTip: modelData === "schedule" ? "18:00〜6:00 はダーク" : ""
                horizontalPadding: Tokens.space.sm
                labelSize: Typography.size.label
                highlighted: ThemeService.configuredMode === modelData
                checkable: true
                onClicked: ThemeService.setMode(modelData)
            }
        }
    }

    Text {
        Layout.topMargin: Tokens.space.base
        text: "テーマ"
        color: Colors.content.primary
        font.family: Typography.family.ui
        font.weight: Typography.weight.bold
        font.pixelSize: Typography.size.body
    }

    Flow {
        Layout.fillWidth: true
        spacing: Tokens.space.sm

        Repeater {
            model: ThemeService.availablePalettes

            delegate: Ui.Button {
                required property var modelData

                text: modelData.label
                highlighted: ThemeService.currentPalette === modelData.name
                checkable: true
                onClicked: ThemeService.setPalette(modelData.name)
            }
        }
    }
}

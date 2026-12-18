pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.design.components as Ui
import qs.design.foundations
import qs.features.controlCenter.services

ColumnLayout {
    spacing: Tokens.space.base

    Ui.PanelCard {
        Ui.DetailRow {
            title: "集中タイマー"
            icon: Icons.clock

            Text {
                font.weight: Typography.weight.regular
                text: FocusTimerService.formatTime(FocusTimerService.remaining)
                color: Colors.content.primary
                font.family: Typography.family.mono
                font.pixelSize: Typography.size.title
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.xs

            Repeater {
                model: [1, 5, 10, 25]
                Ui.Button {
                    required property int modelData
                    Layout.fillWidth: true
                    implicitHeight: 30
                    labelSize: 12
                    horizontalPadding: Tokens.space.sm
                    text: modelData + " 分"
                    highlighted: FocusTimerService.duration === modelData * 60
                    enabled: !FocusTimerService.running
                    onClicked: FocusTimerService.setDuration(modelData)
                }
            }

            Ui.Button {
                implicitHeight: 30
                labelSize: 12
                horizontalPadding: Tokens.space.sm
                text: FocusTimerService.running ? "停止" : FocusTimerService.remaining > 0 && FocusTimerService.remaining < FocusTimerService.duration ? "再開" : "開始"
                variant: Ui.Button.Primary
                onClicked: FocusTimerService.toggle()
            }
        }
    }

    Ui.PanelCard {
        Ui.DetailRow {
            title: "ストップウォッチ"
            subtitle: FocusTimerService.formatTime(FocusTimerService.stopwatchMs / 1000)

            Ui.Button {
                text: FocusTimerService.stopwatchRunning ? "停止" : "開始"
                implicitHeight: 30
                horizontalPadding: Tokens.space.md
                onClicked: FocusTimerService.toggleStopwatch()
            }
            Ui.Button {
                text: "リセット"
                implicitHeight: 30
                horizontalPadding: Tokens.space.md
                onClicked: FocusTimerService.resetStopwatch()
            }
        }
    }
}

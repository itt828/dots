pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.design.components as Ui
import qs.design.foundations
import qs.features.bar.widgets as BarUi

ColumnLayout {
    Layout.fillWidth: true
    spacing: Tokens.space.lg

    Ui.PanelCard {
        padding: Tokens.space.lg
        spacing: Tokens.space.lg

        Ui.SectionLabel {
            text: "Ui.SummaryCard"
        }

        StoryTextField {
            id: titleText

            label: "タイトル・アイコンラベル"
            text: "内蔵スピーカー"
        }

        StoryTextField {
            id: subtitleText

            label: "補足（カード・詳細行）"
            text: "既定の出力デバイス"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.md

            Ui.SummaryCard {
                title: titleText.text
                subtitle: subtitleText.text
                icon: Icons.volumeHigh
                compact: true
                active: true
                onClicked: active = !active
            }

            Ui.SummaryCard {
                title: "Bluetooth"
                subtitle: active ? "オン" : "オフ"
                icon: Icons.bluetooth
                compact: true
                onClicked: active = !active
            }
        }

        Ui.SectionLabel {
            text: "Ui.DetailRow / Ui.IconLabel"
        }

        Ui.DetailRow {
            title: titleText.text
            subtitle: subtitleText.text
            icon: Icons.volumeHigh
        }

        Ui.IconLabel {
            text: titleText.text
            icon: Icons.volumeHigh
        }
    }

    Ui.PanelCard {
        padding: Tokens.space.lg
        spacing: Tokens.space.lg

        Ui.SectionLabel {
            text: "Ui.ProgressBar"
        }

        Ui.ProgressBar {
            Layout.fillWidth: true
            value: 0.65
        }

        Ui.SectionLabel {
            text: "BarUi.BarValue / Ui.CircularValue"
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.space.xl

            BarUi.BarValue {
                iconName: Icons.volumeMedium
                value: 0.4
                progressColor: Colors.progress.fill
            }

            Ui.CircularValue {
                iconName: Icons.batteryHigh
                value: 0.8
                progressColor: Colors.progress.fill
                trackColor: Colors.progress.track
            }
        }

        Ui.SectionLabel {
            text: "Ui.MarqueeText"
        }

        StoryTextField {
            id: sampleText
            label: "表示する文字"
            text: "マウスを重ねると、長いテキストがスクロールします"
        }

        Ui.MarqueeText {
            font.weight: Typography.weight.regular
            Layout.fillWidth: true
            Layout.maximumWidth: 200
            text: sampleText.text
            color: Colors.content.primary
            font.family: Typography.family.ui
            font.pixelSize: Typography.size.body
        }
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.ui.theme
import qs.ui.widgets

ColumnLayout {
    Layout.fillWidth: true
    spacing: Tokens.space.lg

    QsPanelCard {
        padding: Tokens.space.lg
        spacing: Tokens.space.lg

        QsSectionLabel {
            text: "QsSummaryCard"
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

            QsSummaryCard {
                title: titleText.text
                subtitle: subtitleText.text
                icon: Icons.volumeHigh
                compact: true
                active: true
                onClicked: active = !active
            }

            QsSummaryCard {
                title: "Bluetooth"
                subtitle: active ? "オン" : "オフ"
                icon: Icons.bluetooth
                compact: true
                onClicked: active = !active
            }
        }

        QsSectionLabel {
            text: "QsDetailRow / QsIconLabel"
        }

        QsDetailRow {
            title: titleText.text
            subtitle: subtitleText.text
            icon: Icons.volumeHigh
        }

        QsIconLabel {
            text: titleText.text
            icon: Icons.volumeHigh
        }
    }

    QsPanelCard {
        padding: Tokens.space.lg
        spacing: Tokens.space.lg

        QsSectionLabel {
            text: "QsProgressBar"
        }

        QsProgressBar {
            Layout.fillWidth: true
            value: 0.65
        }

        QsSectionLabel {
            text: "QsBarValue / QsCircularValue"
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.space.xl

            QsBarValue {
                iconName: Icons.volumeMedium
                value: 0.4
                progressColor: Colors.progress.fill
            }

            QsCircularValue {
                iconName: Icons.batteryHigh
                value: 0.8
                progressColor: Colors.progress.fill
                trackColor: Colors.progress.track
            }
        }

        QsSectionLabel {
            text: "QsMarqueeText"
        }

        StoryTextField {
            id: sampleText
            label: "表示する文字"
            text: "マウスを重ねると、長いテキストがスクロールします"
        }

        QsMarqueeText {
            font.weight: Tokens.font.weight.regular
            Layout.fillWidth: true
            Layout.maximumWidth: 200
            text: sampleText.text
            color: Colors.content.primary
            font.family: Tokens.font.family.ui
            font.pixelSize: Tokens.font.size.body
        }
    }
}

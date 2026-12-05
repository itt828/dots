pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.core.ui.foundations
import qs.core.ui.components as Ui

Ui.PanelCard {
    id: root

    property real level: 0.55

    padding: Tokens.space.lg
    spacing: Tokens.space.lg

    component SwitchSample: RowLayout {
        id: sample

        required property string label
        property alias checked: control.checked

        Ui.Switch {
            id: control
            Accessible.name: sample.label
            onToggled: value => control.checked = value
        }

        Ui.SectionLabel {
            text: sample.label
        }
    }

    Ui.SectionLabel {
        text: "Ui.Switch"
    }

    Flow {
        Layout.fillWidth: true
        spacing: Tokens.space.lg

        SwitchSample {
            label: "オンから"
            checked: true
        }

        SwitchSample {
            label: "オフから"
        }

        SwitchSample {
            label: "無効"
            checked: true
            enabled: false
        }
    }

    Ui.SectionLabel {
        text: "Ui.Slider"
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.base

        Ui.Slider {
            Layout.fillWidth: true
            Accessible.name: "サンプルスライダー"
            value: root.level
            onMoved: value => root.level = value
        }

        Ui.SectionLabel {
            Layout.minimumWidth: 42
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.level * 100) + "%"
        }
    }

    Ui.Slider {
        Layout.fillWidth: true
        Accessible.name: "無効なスライダー"
        value: 0.3
        enabled: false
    }

    Ui.SectionLabel {
        text: "Ui.Choice"
    }

    ListModel {
        id: choices

        ListElement {
            label: "内蔵スピーカー"
        }
        ListElement {
            label: "ヘッドホン"
        }
        ListElement {
            label: "HDMI 出力"
        }
    }

    StoryTextField {
        label: "先頭の選択肢"
        text: choices.get(0).label
        onTextEdited: value => choices.setProperty(0, "label", value)
    }

    Flow {
        Layout.fillWidth: true
        spacing: Tokens.space.md

        Ui.Choice {
            model: choices
            textRole: "label"
        }

        Ui.Choice {
            model: ["利用不可"]
            enabled: false
        }
    }
}

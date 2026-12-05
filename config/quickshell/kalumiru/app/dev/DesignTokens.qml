pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.core.ui.foundations
import qs.core.ui.components as Ui

ColumnLayout {
    id: root

    property int section: 0
    property bool motionAtEnd: false

    Layout.fillWidth: true
    spacing: Tokens.space.lg

    component TokenValue: Text {
        color: Colors.content.primary
        font.family: Tokens.font.family.mono
        font.pixelSize: Tokens.font.size.label
        font.weight: Tokens.font.weight.regular
    }

    Text {
        text: "デザイントークン"
        color: Colors.content.primary
        font.family: Tokens.font.family.ui
        font.pixelSize: Tokens.font.size.heading
        font.weight: Tokens.font.weight.bold
    }

    Flow {
        Layout.fillWidth: true
        spacing: Tokens.space.md

        Repeater {
            model: ["カラー", "文字", "寸法・モーション"]
            delegate: Ui.Button {
                required property int index
                required property string modelData

                text: modelData
                checkable: true
                highlighted: root.section === index
                onClicked: root.section = index
            }
        }
    }

    ColorTokens {
        visible: root.section === 0
    }

    Ui.PanelCard {
        visible: root.section === 1
        padding: Tokens.space.lg
        spacing: Tokens.space.base

        Ui.SectionLabel {
            text: "font.family.ui · " + Tokens.font.family.ui
        }

        Ui.SectionLabel {
            text: "font.family.mono · " + Tokens.font.family.mono
        }

        StoryTextField {
            id: fontSample

            label: "プレビュー文字列"
            text: "日本語 Aa 0123"
        }

        Repeater {
            model: [
                ["font.size.display", Tokens.font.size.display, "大見出し"],
                ["font.size.title", Tokens.font.size.title, "パネル見出し"],
                ["font.size.heading", Tokens.font.size.heading, "見出し"],
                ["font.size.subtitle", Tokens.font.size.subtitle, "小見出し"],
                ["font.size.body", Tokens.font.size.body, "本文"],
                ["font.size.label", Tokens.font.size.label, "ラベル"],
                ["font.size.caption", Tokens.font.size.caption, "補足"]
            ]
            delegate: ColumnLayout {
                id: typeSample

                required property var modelData

                Layout.fillWidth: true
                spacing: Tokens.space.xs

                TokenValue {
                    text: typeSample.modelData[0] + "  " + typeSample.modelData[1] + " px · " + typeSample.modelData[2]
                }

                Text {
                    font.weight: Tokens.font.weight.regular
                    Layout.fillWidth: true
                    text: fontSample.text
                    color: Colors.content.primary
                    font.family: Tokens.font.family.ui
                    font.pixelSize: typeSample.modelData[1]
                    wrapMode: Text.Wrap
                }
            }
        }

        Ui.SectionLabel {
            text: "フォントウェイト"
        }

        Repeater {
            model: [
                ["font.weight.regular", Tokens.font.weight.regular],
                ["font.weight.medium", Tokens.font.weight.medium],
                ["font.weight.semibold", Tokens.font.weight.semibold],
                ["font.weight.bold", Tokens.font.weight.bold]
            ]

            delegate: RowLayout {
                id: weightSample

                required property var modelData
                Layout.fillWidth: true
                spacing: Tokens.space.lg

                TokenValue {
                    text: weightSample.modelData[0]
                }

                Text {
                    Layout.fillWidth: true
                    text: fontSample.text
                    color: Colors.content.primary
                    font.family: Tokens.font.family.ui
                    font.pixelSize: Tokens.font.size.body
                    font.weight: weightSample.modelData[1]
                    wrapMode: Text.Wrap
                }
            }
        }
    }

    Ui.PanelCard {
        visible: root.section === 2
        padding: Tokens.space.lg
        spacing: Tokens.space.lg

        Ui.SectionLabel {
            text: "角丸"
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.space.lg

            Repeater {
                model: [
                    ["corner.xs", Tokens.corner.xs],
                    ["corner.sm", Tokens.corner.sm],
                    ["corner.md", Tokens.corner.md],
                    ["corner.lg", Tokens.corner.lg],
                    ["corner.xl", Tokens.corner.xl],
                    ["corner.xxl", Tokens.corner.xxl]
                ]
                delegate: ColumnLayout {
                    id: corner

                    required property var modelData
                    spacing: Tokens.space.xs

                    Rectangle {
                        Layout.preferredWidth: 58
                        Layout.preferredHeight: 42
                        color: Colors.surface.inset
                        border.color: Colors.border.control
                        radius: corner.modelData[1]
                    }

                    TokenValue {
                        text: corner.modelData[0]
                    }

                    Ui.SectionLabel {
                        text: corner.modelData[1] + " px"
                    }
                }
            }
        }

        Ui.SectionLabel {
            text: "余白・間隔"
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.space.lg

            Repeater {
                model: [
                    ["space.xxs", Tokens.space.xxs],
                    ["space.xs", Tokens.space.xs],
                    ["space.sm", Tokens.space.sm],
                    ["space.md", Tokens.space.md],
                    ["space.base", Tokens.space.base],
                    ["space.lg", Tokens.space.lg],
                    ["space.xl", Tokens.space.xl],
                    ["space.xxl", Tokens.space.xxl],
                    ["space.xxxl", Tokens.space.xxxl]
                ]
                delegate: ColumnLayout {
                    id: gap

                    required property var modelData
                    spacing: Tokens.space.xs

                    Row {
                        Layout.preferredHeight: 20
                        spacing: gap.modelData[1]

                        Rectangle {
                            width: 18
                            height: parent.height
                            color: Colors.action.primary.background
                        }

                        Rectangle {
                            width: 18
                            height: parent.height
                            color: Colors.action.primary.background
                        }
                    }

                    TokenValue {
                        text: gap.modelData[0]
                    }

                    Ui.SectionLabel {
                        text: gap.modelData[1] + " px"
                    }
                }
            }
        }

        Ui.SectionLabel {
            text: "バーとパネル"
        }

        Repeater {
            model: [
                ["layout.barHeight", Tokens.layout.barHeight, "バーの高さ"],
                ["layout.barInset", Tokens.layout.barInset, "バー外側の余白"],
                ["layout.panelTop", Tokens.layout.panelTop, "バー下の表示位置"],
                ["layout.panelInset", Tokens.layout.panelInset, "ポップアップの端からの距離"],
                ["layout.panelWidth", Tokens.layout.panelWidth, "コントロールセンターの幅"],
                ["layout.barWideBreakpoint", Tokens.layout.barWideBreakpoint, "バーの表示を広げるしきい値"]
            ]
            delegate: RowLayout {
                id: dimension

                required property var modelData

                Layout.fillWidth: true
                spacing: Tokens.space.md

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.space.xs

                    TokenValue {
                        text: dimension.modelData[0]
                    }

                    Ui.SectionLabel {
                        Layout.fillWidth: true
                        text: dimension.modelData[2]
                        wrapMode: Text.Wrap
                    }
                }

                TokenValue {
                    text: dimension.modelData[1] + " px"
                }
            }
        }
    }

    Ui.PanelCard {
        visible: root.section === 2

        Ui.SectionLabel {
            text: "影"
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.space.lg

            Repeater {
                model: [
                    ["shadow.bar", Tokens.shadow.bar],
                    ["shadow.toast", Tokens.shadow.toast],
                    ["shadow.window", Tokens.shadow.window]
                ]

                delegate: ColumnLayout {
                    id: shadowSample

                    required property var modelData
                    readonly property Tokens.ShadowStyle preset: modelData[1]
                    spacing: Tokens.space.xs

                    Item {
                        Layout.preferredWidth: 120
                        Layout.preferredHeight: swatch.height + shadowSample.preset.padding * 2

                        Ui.WindowShadow {
                            surface: swatch
                            preset: shadowSample.preset
                        }

                        Rectangle {
                            id: swatch
                            anchors.centerIn: parent
                            width: 64
                            height: 32
                            radius: Tokens.corner.md
                            color: Colors.surface.floating
                        }
                    }

                    TokenValue {
                        text: shadowSample.modelData[0]
                    }

                    Ui.SectionLabel {
                        text: "ぼかし " + shadowSample.preset.blur + " px / 下方向 " + shadowSample.preset.offsetY + " px"
                    }
                }
            }
        }
    }

    Ui.PanelCard {
        visible: root.section === 2
        padding: Tokens.space.lg
        spacing: Tokens.space.base

        RowLayout {
            Layout.fillWidth: true

            Ui.SectionLabel {
                Layout.fillWidth: true
                text: "モーション"
            }

            Ui.Button {
                text: "再生"
                onClicked: root.motionAtEnd = !root.motionAtEnd
            }
        }

        Repeater {
            model: [
                ["motion.fast", Tokens.motion.fast, "操作への反応"],
                ["motion.normal", Tokens.motion.normal, "通常の遷移"],
                ["motion.enter", Tokens.motion.enter, "表示"],
                ["motion.exit", Tokens.motion.exit, "非表示"]
            ]
            delegate: ColumnLayout {
                id: motion

                required property var modelData

                Layout.fillWidth: true
                spacing: Tokens.space.xs

                RowLayout {
                    Layout.fillWidth: true

                    TokenValue {
                        Layout.fillWidth: true
                        text: motion.modelData[0] + "  " + motion.modelData[1] + " ms"
                    }

                    Ui.SectionLabel {
                        text: motion.modelData[2]
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 18
                    radius: Tokens.corner.md
                    color: Colors.surface.inset

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12
                        height: 12
                        radius: Tokens.corner.sm
                        color: Colors.progress.fill
                        x: root.motionAtEnd ? parent.width - width - 3 : 3

                        Behavior on x {
                            NumberAnimation {
                                duration: motion.modelData[1]
                            }
                        }
                    }
                }
            }
        }
    }
}

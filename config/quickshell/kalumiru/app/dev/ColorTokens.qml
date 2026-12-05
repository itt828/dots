pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.core.ui.foundations
import qs.core.ui.components as Ui
import qs.core.services

ColumnLayout {
    id: root

    property string previewMode: ""
    readonly property string mode: previewMode || ThemeService.currentMode
    readonly property var colors: ThemeService.paletteData[mode]
    readonly property color lightBackground: ThemeService.paletteData.light["surface.panel"] ?? "transparent"
    readonly property color darkBackground: ThemeService.paletteData.dark["surface.panel"] ?? "transparent"

    Layout.fillWidth: true
    spacing: Tokens.space.lg

    component ColorGroup: Ui.PanelCard {
        id: group

        required property string title
        required property var tokens

        padding: Tokens.space.lg
        spacing: Tokens.space.base

        Text {
            text: group.title
            color: Colors.content.primary
            font.family: Tokens.font.family.ui
            font.pixelSize: Tokens.font.size.body
            font.weight: Tokens.font.weight.bold
        }

        GridLayout {
            Layout.fillWidth: true
            columns: Math.max(1, Math.min(3, Math.floor((width + 8) / 135)))
            columnSpacing: Tokens.space.md
            rowSpacing: Tokens.space.lg

            Repeater {
                model: group.tokens
                delegate: ColumnLayout {
                    id: tile

                    required property var modelData
                    readonly property color swatch: root.colors[modelData]

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.alignment: Qt.AlignTop
                    spacing: Tokens.space.xs

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        color: tile.swatch
                        radius: Tokens.corner.sm
                        gradient: tile.swatch.a < 1 ? splitBackground : null

                        Gradient {
                            id: splitBackground

                            orientation: Gradient.Horizontal
                            GradientStop {
                                position: 0
                                color: root.lightBackground
                            }
                            GradientStop {
                                position: 0.5
                                color: root.lightBackground
                            }
                            GradientStop {
                                position: 0.5
                                color: root.darkBackground
                            }
                            GradientStop {
                                position: 1
                                color: root.darkBackground
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: tile.swatch.a < 1 ? tile.swatch : "transparent"
                            radius: parent.radius
                            border.width: Tokens.stroke.border
                            border.color: Colors.border.subtle
                        }
                    }

                    Text {
                        font.weight: Tokens.font.weight.regular
                        Layout.fillWidth: true
                        text: tile.modelData
                        color: Colors.content.primary
                        font.family: Tokens.font.family.mono
                        font.pixelSize: Tokens.font.size.label
                        elide: Text.ElideRight
                    }

                    TextEdit {
                        font.weight: Tokens.font.weight.regular
                        Layout.fillWidth: true
                        text: tile.swatch.toString().toUpperCase()
                        color: Colors.content.secondary
                        font.family: Tokens.font.family.mono
                        font.pixelSize: Tokens.font.size.label
                        readOnly: true
                        selectByMouse: true
                        selectionColor: Colors.selection.text.background
                        selectedTextColor: Colors.selection.text.foreground
                        Accessible.name: tile.modelData + " の色コード"
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.space.md

        Ui.Choice {
            model: ["現在のモード", "ライト", "ダーク"]
            Accessible.name: "カラープレビューのモード"
            onActivated: index => root.previewMode = ["", "light", "dark"][index]
        }

        Ui.SectionLabel {
            Layout.fillWidth: true
            text: ThemeService.currentPalette + " / " + root.mode
            elide: Text.ElideRight
        }
    }

    Repeater {
        model: [
            { title: "面・文字・境界", groups: ["surface", "content", "border"] },
            { title: "フォーカス・操作", groups: ["focus", "interaction", "action"] },
            { title: "選択", groups: ["selection"] },
            { title: "状態通知", groups: ["status"] },
            { title: "進捗・スイッチ", groups: ["progress", "toggle"] },
            { title: "効果（透過色は #AARRGGBB）", groups: ["effect"] }
        ]

        delegate: ColorGroup {
            required property var modelData
            title: modelData.title
            tokens: Object.keys(root.colors).filter(key => modelData.groups.includes(key.split(".")[0]))
        }
    }
}

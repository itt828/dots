pragma ComponentBehavior: Bound
import QtCore
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import Quickshell.Io
import qs.core.services
import qs.core.settings
import qs.design.components as Ui
import qs.design.foundations
import qs.features.controlCenter.services
import qs.features.controlCenter.widgets

ColumnLayout {
    id: root

    signal sectionRequested(string section)
    signal searchRequested(string scope)
    signal clipboardRequested()

    required property string outputName
    readonly property bool modalDialogOpen: sectionsStack.selectedPage?.modalDialogOpen ?? false
    required property string currentSection
    required property var searchScopes
    readonly property var sections: [
        {
            key: "display",
            label: "ディスプレイ"
        },
        {
            key: "appearance",
            label: "外観とバー"
        },
        {
            key: "launcher",
            label: "検索"
        },
        {
            key: "notifications",
            label: "通知"
        },
        {
            key: "power",
            label: "電源とセッション"
        }
    ]
    readonly property var outputChoices: [
        {
            value: "",
            label: "全ディスプレイ"
        }
    ].concat(OutputService.screens.map(screen => ({
                value: screen.name,
                label: screen.name
            }))).concat(SettingsService.targetScreens.length > 1 ? [
        {
            value: SettingsService.targetScreens.join(","),
            label: "選択済みの画面"
        }
    ] : [])
    readonly property int outputSelection: outputChoices.findIndex(item => item.value === SettingsService.targetScreens.join(","))

    spacing: Tokens.space.md

    GridLayout {
        id: body
        Layout.fillWidth: true
        columns: root.width < 380 ? 1 : 2
        columnSpacing: Tokens.space.base
        rowSpacing: Tokens.space.md

        Flow {
            Layout.fillWidth: body.columns === 1
            Layout.preferredWidth: body.columns === 2 ? 110 : root.width
            Layout.alignment: Qt.AlignTop
            spacing: Tokens.space.xs

            Repeater {
                model: root.sections
                Ui.Button {
                    required property var modelData
                    width: body.columns === 2 ? 110 : implicitWidth
                    implicitHeight: 31
                    horizontalPadding: Tokens.space.xs
                    labelSize: Typography.size.label
                    text: modelData.label
                    variant: Ui.Button.Ghost
                    highlighted: root.currentSection === modelData.key
                    checkable: true
                    onClicked: root.sectionRequested(modelData.key)
                }
            }
        }

        Ui.PageStack {
            id: sectionsStack

            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.alignment: Qt.AlignTop
            currentIndex: Math.max(0, root.sections.findIndex(section => section.key === root.currentSection))
            animate: root.visible
            pages: [displaySettings, appearanceSettings, searchSettings, notificationSettings, powerSettings]
        }
    }

    Ui.PanelCard {
        Ui.SectionLabel {
            text: "設定の読み込み元"
        }
        Ui.SectionLabel {
            Layout.fillWidth: true
            visible: text !== ""
            text: SettingsService.diagnostic
            color: Colors.status.error.foreground
            wrapMode: Text.Wrap
        }
        Repeater {
            model: ({
                display: [["bar.outputs", "バーを表示する画面"]],
                appearance: [
                    ["appearance.palette", "配色"], ["appearance.mode", "表示モード"],
                    ["appearance.motion_scale", "アニメーション"], ["bar.show_media", "バーのメディア表示"],
                    ["control_center.show_media", "概要のメディア表示"]
                ],
                launcher: [["launcher.favorites", "お気に入り"]],
                notifications: [["notifications.toast_timeout_ms", "通知の表示時間"], ["notifications.keep_history", "通知履歴"]],
                power: [["session.lid_behavior", "蓋を閉じたときの動作"]]
            })[root.currentSection] ?? []

            delegate: Ui.DetailRow {
                id: preference
                required property var modelData
                readonly property string source: SettingsService.source(modelData[0])
                title: modelData[1]
                subtitle: ({ config: "config.toml", preferences: "設定画面で保存", defaults: "既定値" })[source] ?? "読み込み中"

                Ui.Button {
                    text: "リセット"
                    visible: preference.source === "preferences"
                    onClicked: SettingsService.reset(preference.modelData[0])
                }
            }
        }
    }

    Component {
        id: displaySettings

        ColumnLayout {
            spacing: Tokens.space.md

            Ui.SectionLabel {
                text: "接続中のディスプレイ"
            }
            Ui.PanelCard {
                Repeater {
                    model: OutputService.screens

                    Ui.DetailRow {
                        required property var modelData
                        title: OutputService.name(modelData)
                        subtitle: OutputService.resolution(modelData) + (modelData.name === root.outputName ? " · この画面" : "")
                        icon: Icons.monitor
                    }
                }
            }

            Ui.SectionLabel {
                text: "表示とバー"
            }
            Ui.PanelCard {
                Ui.DetailRow {
                    title: "バーの表示先"
                    subtitle: "画面ごとのワークスペース"

                    Ui.Choice {
                        Layout.preferredWidth: 116
                        Accessible.name: "バーの表示先"
                        model: root.outputChoices
                        textRole: "label"
                        valueRole: "value"
                        currentIndex: root.outputSelection
                        displayText: currentIndex < 0 ? SettingsService.targetScreens.join(", ") : currentText
                        onActivated: index => {
                            const output = root.outputChoices[index].value;
                            if (!output)
                                SettingsService.set("bar.outputs", []);
                            else if (output !== SettingsService.targetScreens.join(","))
                                SettingsService.set("bar.outputs", [output]);
                        }
                    }
                }

                Ui.DetailRow {
                    title: "夜間モード"
                    subtitle: AppearanceService.nightStatus || (AppearanceService.canSetNight ? "暖色の画面表示" : "wlsunset が必要です")

                    Ui.Switch {
                        Accessible.name: "夜間モード"
                        enabled: AppearanceService.canSetNight
                        checked: AppearanceService.nightEnabled
                        onToggled: AppearanceService.toggleNight()
                    }
                }
            }
        }
    }

    Component {
        id: appearanceSettings

        ColumnLayout {
            readonly property bool modalDialogOpen: wallpaperDialog.visible

            spacing: Tokens.space.md
            onEnabledChanged: if (!enabled && wallpaperDialog.visible)
                wallpaperDialog.reject()

            Ui.PanelCard {
                ThemeSwitcher {
                    Layout.fillWidth: true
                }
            }

            Ui.SectionLabel {
                text: "トップバー"
            }
            Ui.PanelCard {
                Ui.DetailRow {
                    title: "中央のメディア表示"
                    subtitle: "曲名と再生コントロール"

                    Ui.Switch {
                        Accessible.name: "中央のメディア表示"
                        checked: SettingsService.barMedia
                        onToggled: checked => SettingsService.set("bar.show_media", checked)
                    }
                }
                Ui.DetailRow {
                    title: "概要のメディア表示"

                    Ui.Switch {
                        Accessible.name: "概要のメディア表示"
                        checked: SettingsService.showMediaInfo
                        onToggled: checked => SettingsService.set("control_center.show_media", checked)
                    }
                }
            }

            Ui.SectionLabel {
                text: "動き"
            }

            Ui.PanelCard {
                Ui.DetailRow {
                    title: "アニメーション"
                    subtitle: "開閉や切り替えの速さ"

                    Ui.Choice {
                        Layout.preferredWidth: 108
                        Accessible.name: "アニメーションの速さ"
                        model: [
                            {
                                label: "速い",
                                duration: 140
                            },
                            {
                                label: "標準",
                                duration: 200
                            },
                            {
                                label: "ゆっくり",
                                duration: 300
                            },
                            {
                                label: "なし",
                                duration: 0
                            }
                        ]
                        textRole: "label"
                        valueRole: "duration"
                        currentIndex: model.findIndex(option => option.duration === (SettingsService.motionScale * 200))
                        displayText: currentIndex < 0 ? (SettingsService.motionScale * 200) + " ms" : currentText
                        onActivated: index => SettingsService.set("appearance.motion_scale", valueAt(index) / 200)
                    }
                }
            }

            Ui.SectionLabel {
                text: "壁紙"
            }
            Ui.PanelCard {
                Ui.DetailRow {
                    title: "デスクトップの壁紙"
                    subtitle: AppearanceService.wallpaperStatus || (AppearanceService.canSetWallpaper ? "すべてのディスプレイに適用" : "awww が必要です")

                    Ui.Button {
                        text: "画像を選ぶ"
                        implicitHeight: 32
                        horizontalPadding: Tokens.space.sm
                        labelSize: Typography.size.label
                        enabled: AppearanceService.canSetWallpaper
                        onClicked: wallpaperDialog.open()
                    }
                }
            }
            FileDialog {
                id: wallpaperDialog

                // Keep the chooser in the layer-shell window so it stacks above the panel.
                options: FileDialog.DontUseNativeDialog
                popupType: Controls.Popup.Item
                title: "壁紙の画像を選ぶ"
                currentFolder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
                fileMode: FileDialog.OpenFile
                nameFilters: ["画像 (*.png *.jpg *.jpeg *.webp *.avif *.bmp *.gif)"]
                onAccepted: AppearanceService.setWallpaper(selectedFile)
            }
        }
    }

    Component {
        id: searchSettings

        ColumnLayout {
            spacing: Tokens.space.md

            Ui.SectionLabel {
                text: "検索対象のプレフィックス"
            }
            Ui.PanelCard {
                Repeater {
                    model: root.searchScopes.slice(1)

                    Ui.DetailRow {
                        id: searchRow

                        required property var modelData
                        title: modelData.label
                        Ui.Button {
                            text: searchRow.modelData.prefix
                            toolTip: searchRow.modelData.label + "を検索"
                            implicitHeight: 27
                            horizontalPadding: Tokens.space.md
                            onClicked: root.searchRequested(searchRow.modelData.key)
                        }
                    }
                }
            }

            Ui.SectionLabel {
                text: "「/」で対象一覧を表示"
            }

            Ui.PanelCard {
                Ui.DetailRow {
                    title: "クリップボード履歴"
                    Ui.Button {
                        text: "開く"
                        toolTip: "クリップボード履歴を開く"
                        implicitHeight: 27
                        horizontalPadding: Tokens.space.md
                        onClicked: root.clipboardRequested()
                    }
                }
            }
        }
    }

    Component {
        id: notificationSettings

        ColumnLayout {
            spacing: Tokens.space.md

            Ui.SectionLabel {
                text: "通知ポップアップ"
            }
            Ui.PanelCard {
                Ui.DetailRow {
                    title: "表示時間"
                    subtitle: "ポインターやフォーカスで停止"

                    Ui.Choice {
                        Layout.preferredWidth: 70
                        Accessible.name: "通知の表示時間"
                        textRole: "label"
                        valueRole: "seconds"
                        model: [5, 8, 12, 20].map(seconds => ({
                                    seconds: seconds,
                                    label: seconds + " 秒"
                                }))
                        currentIndex: model.findIndex(option => option.seconds === (SettingsService.notificationTimeout / 1000))
                        onActivated: index => SettingsService.set("notifications.toast_timeout_ms", valueAt(index) * 1000)
                    }
                }
                Ui.DetailRow {
                    title: "おやすみモード"
                    subtitle: "ポップアップを一時停止"

                    Ui.Switch {
                        Accessible.name: "おやすみモード"
                        checked: NotificationService.dnd
                        onToggled: checked => NotificationService.dnd = checked
                    }
                }
                Ui.DetailRow {
                    title: "通知履歴"
                    subtitle: "通知センターで後から確認"

                    Ui.Switch {
                        Accessible.name: "通知履歴"
                        checked: SettingsService.notificationHistory
                        onToggled: checked => SettingsService.set("notifications.keep_history", checked)
                    }
                }
            }

            Ui.Button {
                text: "サンプル通知を表示"
                icon: Icons.bell
                labelSize: Typography.size.label
                horizontalPadding: Tokens.space.md
                onClicked: sampleNotification.running = true

                Process {
                    id: sampleNotification

                    command: ["notify-send", "--app-name=kalumiru", "サンプル通知", "下のバーは通知が消えるまでの残り時間です。"]
                }
            }
        }
    }

    Component {
        id: powerSettings

        ColumnLayout {
            spacing: Tokens.space.base

            LidSettings {
                Layout.fillWidth: true
            }
            KeyboardBacklight {
                Layout.fillWidth: true
            }
        }
    }
}

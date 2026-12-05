pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.features.controlCenter.widgets
import qs.core.ui.foundations
import qs.core
import "pages"
import qs.core.ui.components as Ui
import qs.core.services

Scope {
    id: root

    required property var popupTriggerRegion
    required property var searchScopes
    readonly property var pages: ["home", "calendar", "monitor", "focus", "audio", "network", "bluetooth", "settings"]
    readonly property var tabs: [
        {
            page: "home",
            label: "概要"
        },
        {
            page: "network",
            label: "ネットワーク"
        },
        {
            page: "bluetooth",
            label: "Bluetooth"
        },
        {
            page: "audio",
            label: "音声"
        },
        {
            page: "settings",
            label: "設定"
        }
    ]

    Variants {
        model: Quickshell.screens

        Ui.OverlayWindow {
            id: panel
            required property var modelData
            readonly property string currentPage: Overlays.controlCenter.options.page ?? "home"
            readonly property bool compact: surface.width < 405
            readonly property int padding: compact ? Tokens.space.lg : Tokens.space.xl
            readonly property int topInset: Tokens.layout.panelTop
            readonly property bool modalDialogOpen: content.selectedPage?.modalDialogOpen ?? false

            function navigate(page: string): void {
                Overlays.controlCenter.open(modelData.name, { page, section: Overlays.controlCenter.options.section });
            }

            screen: modelData
            WlrLayershell.namespace: "kalumiru:control-center"
            WlrLayershell.keyboardFocus: !popupActive ? WlrKeyboardFocus.None : modalDialogOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
            popupSurface: surface
            popupActive: Overlays.controlCenter.shown(modelData.name)
            passthroughRegion: modalDialogOpen ? null : root.popupTriggerRegion(panel.screen)
            blurEnabled: false
            onDismissed: Overlays.controlCenter.close()

            Ui.PopupSurface {
                id: surface

                shown: panel.popupActive
                anchors {
                    top: parent.top
                    topMargin: panel.topInset
                    right: parent.right
                    rightMargin: Tokens.layout.panelInset
                }
                entryX: 10
                entryY: -15
                width: Math.max(1, Math.min(Tokens.layout.panelWidth, panel.modelData.width - Tokens.layout.panelInset * 2))
                height: Math.max(1, Math.min(panel.modelData.height - anchors.topMargin - 24, panel.padding * 2 + header.implicitHeight + nav.implicitHeight + content.implicitHeight + 24))
                color: Colors.surface.panel
                radius: Tokens.corner.xxl
                border.color: Colors.border.subtle
                border.width: Tokens.stroke.border
                clip: true
                Behavior on height {
                    enabled: surface.shown && surface.progress >= 0.99
                    Ui.NumberAnimation {}
                }
                onShownChanged: if (shown)
                    Qt.callLater(() => surface.forceActiveFocus())
                Keys.onEscapePressed: Overlays.controlCenter.close()

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: panel.padding
                    spacing: Tokens.space.lg

                    RowLayout {
                        id: header
                        Layout.fillWidth: true
                        spacing: Tokens.space.md

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Tokens.space.xs

                            Ui.MarqueeText {
                                Layout.fillWidth: true
                                text: "コントロールセンター"
                                color: Colors.content.primary
                                font.family: Tokens.font.family.ui
                                font.pixelSize: Tokens.font.size.title
                                font.weight: Tokens.font.weight.bold
                            }
                            Ui.MarqueeText {
                                font.weight: Tokens.font.weight.regular
                                Layout.fillWidth: true
                                text: OutputService.label(panel.modelData)
                                color: Colors.content.secondary
                                font.family: Tokens.font.family.ui
                                font.pixelSize: Tokens.font.size.label
                            }
                        }

                        Ui.Button {
                            visible: panel.currentPage !== 7
                            icon: Icons.settings
                            toolTip: "設定"
                            variant: Ui.Button.Ghost
                            onClicked: Overlays.controlCenter.open(panel.modelData.name, { page: "settings" })
                        }
                        Ui.Button {
                            icon: Icons.x
                            toolTip: "閉じる"
                            variant: Ui.Button.Ghost
                            onClicked: Overlays.controlCenter.close()
                        }
                    }

                    Rectangle {
                        id: nav
                        Layout.fillWidth: true
                        implicitHeight: 40
                        radius: Tokens.corner.lg
                        color: Colors.surface.inset
                        border.color: Colors.border.subtle

                        readonly property int tabIndex: root.tabs.findIndex(tab => tab.page === panel.currentPage)
                        readonly property Item selectedTab: tabIndex < 0 ? null : tabButtons.itemAt(tabIndex)

                        Rectangle {
                            visible: nav.selectedTab !== null
                            x: nav.selectedTab ? tabRow.x + nav.selectedTab.x : 0
                            y: 4
                            width: nav.selectedTab?.width ?? 0
                            height: nav.height - 8
                            radius: Tokens.corner.md
                            color: Colors.selection.item.background
                            border.width: Tokens.stroke.border
                            border.color: Colors.selection.item.indicator

                            Behavior on x {
                                Ui.NumberAnimation {}
                            }
                            Behavior on width {
                                Ui.NumberAnimation {}
                            }
                        }

                        RowLayout {
                            id: tabRow
                            anchors.fill: parent
                            anchors.margins: Tokens.space.xs
                            spacing: Tokens.space.xs

                            Repeater {
                                id: tabButtons
                                model: root.tabs
                                Ui.Button {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.fillHeight: true
                                    text: modelData.label
                                    horizontalPadding: panel.compact ? Tokens.space.xxs : Tokens.space.sm
                                    labelSize: panel.compact ? Tokens.font.size.caption : Tokens.font.size.label
                                    variant: Ui.Button.Ghost
                                    checkable: true
                                    highlighted: panel.currentPage === modelData.page
                                    drawSelectionBackground: false
                                    onClicked: panel.navigate(modelData.page)
                                }
                            }
                        }
                    }

                    Ui.PageStack {
                        id: content

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        currentIndex: root.pages.indexOf(panel.currentPage)
                        animate: surface.shown && surface.progress >= 0.99
                        navigationOrder: [0, 1, 2, 3, 5, 6, 4, 7]
                        pages: [
                            Component {
                                HomePage {
                                    compact: panel.compact
                                    outputName: panel.modelData.name
                                    onOpenPage: page => panel.navigate(page)
                                }
                            },
                            Component {
                                ScrollPage {
                                    CalendarWidget {
                                        Layout.fillWidth: true
                                    }
                                }
                            },
                            Component {
                                ScrollPage {
                                    SystemMonitorPage {
                                        Layout.fillWidth: true
                                    }
                                }
                            },
                            Component {
                                ScrollPage {
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: Tokens.space.lg
                                        TimerStopwatch {
                                            Layout.fillWidth: true
                                        }
                                        ToolList {
                                            Layout.fillWidth: true
                                            screenTools: ScreenTools
                                        }
                                        Ui.Button {
                                            Layout.fillWidth: true
                                            text: RecorderService.recording ? "録画を停止" : "範囲を選択して画面録画"
                                            icon: Icons.record
                                            enabled: RecorderService.recording || !RecorderService.busy
                                            onClicked: {
                                                if (RecorderService.recording)
                                                    RecorderService.stop();
                                                else
                                                    RecorderService.start(panel.modelData.name, true, Tokens.motion.exit);
                                            }
                                        }
                                    }
                                }
                            },
                            Component {
                                ScrollPage {
                                    AudioPage {
                                        Layout.fillWidth: true
                                        volumeService: VolumeService
                                    }
                                }
                            },
                            Component {
                                ScrollPage {
                                    NetworkPage {
                                        Layout.fillWidth: true
                                        networkService: NetworkService
                                    }
                                }
                            },
                            Component {
                                ScrollPage {
                                    BluetoothPage {
                                        Layout.fillWidth: true
                                        bluetoothService: BluetoothService
                                    }
                                }
                            },
                            Component {
                                ScrollPage {
                                    modalDialogOpen: settingsPage.modalDialogOpen

                                    SettingsPage {
                                        id: settingsPage

                                        currentSection: Overlays.controlCenter.options.section || "display"
                                        searchScopes: root.searchScopes

                                        Layout.fillWidth: true
                                        outputName: panel.modelData.name
                                    }
                                }
                            }
                        ]
                    }
                }
            }
        }
    }

    component ScrollPage: Flickable {
        id: scroll
        default property alias pageContent: body.data
        property bool modalDialogOpen: false

        clip: true
        contentWidth: width
        contentHeight: body.implicitHeight
        implicitHeight: contentHeight
        boundsBehavior: Flickable.StopAtBounds
        onVisibleChanged: if (visible)
            contentY = 0

        ColumnLayout {
            id: body
            width: scroll.width
        }

        Controls.ScrollBar.vertical: Controls.ScrollBar {
            policy: Controls.ScrollBar.AsNeeded
        }
    }
}

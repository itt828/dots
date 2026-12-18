pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.design.components as Ui
import qs.design.foundations
import qs.features.controlCenter.services
import qs.features.controlCenter.widgets
import "pages"

Scope {
    id: root

    required property QtObject overlay
    required property var popupTriggerRegion
    required property var searchScopes
    required property Component toolList

    signal screenshotRequested()
    signal notificationsRequested(string output)
    signal clipboardRequested(string output)
    signal searchRequested(string output, string scope)
    signal powerRequested(string output, Item anchor)

    readonly property var tabs: ControlCenterPages.entries.filter(page => page.tabLabel)

    Variants {
        model: Quickshell.screens

        Ui.OverlayWindow {
            id: panel
            required property var modelData
            readonly property string currentPage: root.overlay.options.page ?? "home"
            readonly property bool compact: surface.width < 405
            readonly property int padding: compact ? Tokens.space.lg : Tokens.space.xl
            readonly property int topInset: Tokens.layout.panelTop
            readonly property bool modalDialogOpen: content.selectedPage?.modalDialogOpen ?? false

            function navigate(page: string): void {
                root.overlay.open(modelData.name, { page, section: root.overlay.options.section });
            }

            screen: modelData
            WlrLayershell.namespace: "kalumiru:control-center"
            WlrLayershell.keyboardFocus: !popupActive ? WlrKeyboardFocus.None : modalDialogOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
            popupSurface: surface
            popupActive: root.overlay.shown(modelData.name)
            passthroughRegion: modalDialogOpen ? null : root.popupTriggerRegion(panel.screen)
            blurEnabled: false
            onDismissed: root.overlay.close()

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
                Keys.onEscapePressed: root.overlay.close()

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
                                font.family: Typography.family.ui
                                font.pixelSize: Typography.size.title
                                font.weight: Typography.weight.bold
                            }
                            Ui.MarqueeText {
                                font.weight: Typography.weight.regular
                                Layout.fillWidth: true
                                text: OutputService.label(panel.modelData)
                                color: Colors.content.secondary
                                font.family: Typography.family.ui
                                font.pixelSize: Typography.size.label
                            }
                        }

                        Ui.Button {
                            visible: panel.currentPage !== "settings"
                            icon: Icons.settings
                            toolTip: "設定"
                            variant: Ui.Button.Ghost
                            onClicked: root.overlay.open(panel.modelData.name, { page: "settings" })
                        }
                        Ui.Button {
                            icon: Icons.x
                            toolTip: "閉じる"
                            variant: Ui.Button.Ghost
                            onClicked: root.overlay.close()
                        }
                    }

                    Rectangle {
                        id: nav
                        Layout.fillWidth: true
                        implicitHeight: 40
                        radius: Tokens.corner.lg
                        color: Colors.surface.inset
                        border.color: Colors.border.subtle

                        readonly property int tabIndex: root.tabs.findIndex(tab => tab.key === panel.currentPage)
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
                                    text: modelData.tabLabel
                                    horizontalPadding: panel.compact ? Tokens.space.xxs : Tokens.space.sm
                                    labelSize: panel.compact ? Typography.size.caption : Typography.size.label
                                    variant: Ui.Button.Ghost
                                    checkable: true
                                    highlighted: panel.currentPage === modelData.key
                                    drawSelectionBackground: false
                                    onClicked: panel.navigate(modelData.key)
                                }
                            }
                        }
                    }

                    Ui.PageStack {
                        id: content

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        currentIndex: Math.max(0, ControlCenterPages.indexOf(panel.currentPage))
                        animate: surface.shown && surface.progress >= 0.99
                        pages: {
                            const components = {
                                home: homeContent,
                                calendar: calendarContent,
                                monitor: monitorContent,
                                focus: focusContent,
                                audio: audioContent,
                                network: networkContent,
                                bluetooth: bluetoothContent,
                                settings: settingsContent
                            };
                            return ControlCenterPages.entries.map(page => components[page.key]);
                        }

                        Component {
                            id: homeContent

                            HomePage {
                                compact: panel.compact
                                outputName: panel.modelData.name
                                onOpenPage: page => panel.navigate(page)
                                onDisplaySettingsRequested: root.overlay.open(panel.modelData.name, { page: "settings", section: "display" })
                                onNotificationsRequested: root.notificationsRequested(panel.modelData.name)
                                onClipboardRequested: root.clipboardRequested(panel.modelData.name)
                                onPowerRequested: anchor => root.powerRequested(panel.modelData.name, anchor)
                                onScreenshotRequested: root.screenshotRequested()
                            }
                        }

                        Component {
                            id: calendarContent

                            ScrollPage {
                                CalendarWidget {
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        Component {
                            id: monitorContent

                            ScrollPage {
                                SystemMonitorPage {
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        Component {
                            id: focusContent

                            ScrollPage {
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Tokens.space.lg
                                    TimerStopwatch {
                                        Layout.fillWidth: true
                                    }
                                    Loader {
                                        Layout.fillWidth: true
                                        sourceComponent: root.toolList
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
                                                RecorderService.start(panel.modelData.name, true, Motion.exit);
                                        }
                                    }
                                }
                            }
                        }

                        Component {
                            id: audioContent

                            ScrollPage {
                                AudioPage {
                                    Layout.fillWidth: true
                                    volumeService: VolumeService
                                }
                            }
                        }

                        Component {
                            id: networkContent

                            ScrollPage {
                                NetworkPage {
                                    Layout.fillWidth: true
                                    networkService: NetworkService
                                }
                            }
                        }

                        Component {
                            id: bluetoothContent

                            ScrollPage {
                                BluetoothPage {
                                    Layout.fillWidth: true
                                    bluetoothService: BluetoothService
                                }
                            }
                        }

                        Component {
                            id: settingsContent

                            ScrollPage {
                                modalDialogOpen: settingsPage.modalDialogOpen

                                SettingsPage {
                                    id: settingsPage

                                    currentSection: root.overlay.options.section || "display"
                                    searchScopes: root.searchScopes
                                    onSectionRequested: section => root.overlay.open(panel.modelData.name, { page: "settings", section })
                                    onSearchRequested: scope => root.searchRequested(panel.modelData.name, scope)
                                    onClipboardRequested: root.clipboardRequested(panel.modelData.name)

                                    Layout.fillWidth: true
                                    outputName: panel.modelData.name
                                }
                            }
                        }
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

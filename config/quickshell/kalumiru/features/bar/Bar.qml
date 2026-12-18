pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core.services
import qs.core.settings
import qs.design.components as Ui
import qs.design.foundations
import qs.features.bar.widgets as BarUi

Scope {
    id: root

    required property var screens
    required property string keyboardOutput

    signal pageRequested(string output, string page)
    signal searchRequested(string output)
    signal notificationsRequested(string output)
    signal powerRequested(string output, Item anchor)

    function popupTriggerRegion(output: ShellScreen): Region {
        return barWindows.instances.find(window => window.screen === output)?.popupTriggers ?? null;
    }

    component WidgetPill: BarUi.Pill {
        id: pill

        default property alias content: controls.data
        property bool circular: false
        property int horizontalPadding: Tokens.space.md

        implicitWidth: circular ? implicitHeight : controls.implicitWidth + 2 * horizontalPadding

        RowLayout {
            id: controls

            anchors.centerIn: parent
            width: pill.circular ? Math.min(implicitWidth, pill.width) : Math.max(0, pill.width - 2 * pill.horizontalPadding)
            spacing: 0
        }
    }

    Variants {
        id: barWindows

        model: root.screens

        PanelWindow {
            id: barWindow
            required property var modelData
            readonly property bool expanded: width >= Tokens.layout.barWideBreakpoint
            readonly property Region popupTriggers: Region {
                regions: [searchPill.inputRegion, nowPlaying.inputRegion, clockPill.inputRegion, notificationPill.inputRegion, settingsPill.inputRegion, powerPill.inputRegion]
            }

            screen: modelData
            color: "transparent"
            WlrLayershell.namespace: "kalumiru:bar"
            WlrLayershell.keyboardFocus: root.keyboardOutput === modelData.name ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            exclusiveZone: Tokens.layout.barHeight + Tokens.layout.barInset
            implicitHeight: Tokens.layout.barHeight + 12
            mask: Region {
                regions: [barWindow.popupTriggers, workspacePill.inputRegion, titlePill.inputRegion, trayPill.inputRegion, recordingPill.inputRegion]
            }

            anchors {
                top: true
                left: true
                right: true
            }

            PopupWindow {
                id: mediaMenu

                grabFocus: true
                color: "transparent"
                implicitWidth: visibilityOption.implicitWidth + 8
                implicitHeight: visibilityOption.implicitHeight + 8
                anchor {
                    edges: Edges.Bottom
                    gravity: Edges.Bottom
                    margins.bottom: -Tokens.space.xs
                }

                function openFor(pill: Item): void {
                    anchor.item = pill;
                    visible = true;
                }

                Rectangle {
                    anchors.fill: parent
                    color: Colors.surface.floating
                    radius: Tokens.corner.md
                    border.color: Colors.border.subtle
                    border.width: Tokens.stroke.border

                    Ui.Button {
                        id: visibilityOption

                        anchors.centerIn: parent
                        focus: true
                        text: SettingsService.barMedia ? "メディアを非表示" : "メディアを表示"
                        variant: Ui.Button.Ghost
                        Keys.onEscapePressed: mediaMenu.visible = false
                        onClicked: {
                            mediaMenu.visible = false;
                            SettingsService.set("bar.show_media", !SettingsService.barMedia);
                        }
                    }
                }
            }

            Item {
                id: barContent

                readonly property int gap: Tokens.space.sm
                readonly property real centerLimit: rightRow.x - gap
                readonly property real leftRoom: Math.max(0, centerRow.x - gap)
                readonly property real leftReserve: searchPill.width + (workspaces.displayEntries.length > 0 ? gap + Math.min(workspacePill.implicitWidth, 120) : 0)

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    margins: Tokens.layout.barInset
                }
                height: Tokens.layout.barContentHeight

                Row {
                    anchors.left: parent.left
                    spacing: barContent.gap

                    WidgetPill {
                        id: searchPill

                        circular: true

                        BarUi.SearchButton {
                            radius: height / 2
                            onClicked: root.searchRequested(barWindow.modelData.name)
                        }
                    }

                    WidgetPill {
                        id: workspacePill

                        circular: workspaces.displayEntries.length === 1 && !workspaces.displayEntries[0].is_focused
                        horizontalPadding: Tokens.space.sm
                        width: Math.max(0, Math.min(implicitWidth, barContent.leftRoom - searchPill.width - barContent.gap))
                        visible: workspaces.displayEntries.length > 0 && width >= (circular ? implicitHeight : 36)

                        BarUi.Workspaces {
                            id: workspaces

                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            color: "transparent"
                            workspaceService: NiriService
                            outputName: barWindow.modelData.name
                            showOtherOutputs: true
                        }
                    }

                    WidgetPill {
                        id: titlePill

                        horizontalPadding: Tokens.space.xl
                        width: Math.max(0, Math.min(implicitWidth, 160 + 2 * horizontalPadding, barContent.leftRoom - searchPill.width - barContent.gap - (workspacePill.visible ? workspacePill.width + barContent.gap : 0)))
                        visible: windowTitle.text !== "" && width > 2 * horizontalPadding

                        BarUi.WindowTitle {
                            id: windowTitle

                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            windowService: NiriService
                        }
                    }
                }

                Row {
                    id: centerRow

                    x: Math.max(0, Math.min(barContent.centerLimit - width, Math.max(Math.round((barContent.width - width) / 2), barContent.leftReserve + barContent.gap)))
                    spacing: barContent.gap

                    BarUi.NowPlaying {
                        id: nowPlaying

                        availableWidth: Math.max(0, Math.floor(barContent.centerLimit - barContent.leftReserve - clockPill.width - 2 * barContent.gap))
                        onTrackActivated: busName => {
                            MediaService.selectedBus = busName;
                            root.pageRequested(barWindow.modelData.name, "audio");
                        }

                        TapHandler {
                            acceptedButtons: Qt.RightButton
                            onTapped: mediaMenu.openFor(nowPlaying)
                        }
                    }

                    WidgetPill {
                        id: clockPill

                        BarUi.Clock {
                            radius: height / 2
                            toolTip: "カレンダー · 右クリックでメディア設定"
                            onClicked: root.pageRequested(barWindow.modelData.name, "calendar")
                        }

                        TapHandler {
                            acceptedButtons: Qt.RightButton
                            onTapped: mediaMenu.openFor(clockPill)
                        }
                    }
                }

                Row {
                    id: rightRow

                    anchors.right: parent.right
                    spacing: barContent.gap

                    WidgetPill {
                        id: trayPill

                        circular: tray.itemCount === 1
                        visible: tray.implicitWidth > 0

                        BarUi.Tray {
                            id: tray

                            maximumWidth: Math.min(180, Math.floor(barContent.width * 0.18))
                        }
                    }

                    WidgetPill {
                        id: recordingPill

                        visible: RecorderService.recording

                        Ui.Button {
                            text: "停止"
                            icon: Icons.record
                            toolTip: "画面録画を停止"
                            variant: Ui.Button.Destructive
                            horizontalPadding: Tokens.space.md
                            radius: height / 2
                            onClicked: RecorderService.stop()
                        }
                    }

                    WidgetPill {
                        id: notificationPill

                        circular: notifications.iconOnly

                        BarUi.Notifications {
                            id: notifications

                            radius: height / 2
                            notificationService: NotificationService
                            onClicked: root.notificationsRequested(barWindow.modelData.name)
                        }
                    }

                    WidgetPill {
                        id: settingsPill

                        BarUi.Volume {
                            visible: barWindow.expanded
                            volumeService: VolumeService
                            onClicked: root.pageRequested(barWindow.modelData.name, "audio")
                        }
                        BarUi.Microphone {
                            volumeService: VolumeService
                        }
                        BarUi.Brightness {
                            visible: barWindow.expanded && BrightnessService.initialized
                            brightnessService: BrightnessService
                        }
                        BarUi.Network {
                            showLabel: barWindow.expanded && !MediaService.playing
                            networkService: NetworkService
                            onClicked: root.pageRequested(barWindow.modelData.name, "network")
                        }
                        BarUi.Battery {}
                    }

                    WidgetPill {
                        id: powerPill

                        circular: true

                        BarUi.PowerButton {
                            id: powerButton
                            radius: height / 2
                            onClicked: root.powerRequested(barWindow.modelData.name, powerButton)
                        }
                    }
                }
            }
        }
    }
}

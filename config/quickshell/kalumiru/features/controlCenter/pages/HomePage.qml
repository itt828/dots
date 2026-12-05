pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import Quickshell.Services.UPower
import qs.features.controlCenter.widgets
import qs.app
import qs.ui.foundations
import qs.ui.components as Ui
import qs.platform
import qs.features.search.clipboard
import qs.features.controlCenter
import qs.features.screenTools
import qs.features.session
import qs.features.notifications

Flickable {
    id: root

    required property bool compact
    required property string outputName
    signal openPage(string page)

    readonly property var battery: UPower.displayDevice
    readonly property int connectedBluetoothCount: BluetoothService.devices.filter(device => device.connected).length

    clip: true
    contentWidth: width
    contentHeight: content.implicitHeight
    implicitHeight: contentHeight
    boundsBehavior: Flickable.StopAtBounds

    Controls.ScrollBar.vertical: Controls.ScrollBar {
        policy: Controls.ScrollBar.AsNeeded
    }

    function openNotifications(): void {
        ControlCenterService.close();
        NotificationService.openFor(outputName);
    }

    component QuickTile: Rectangle {
        id: tile

        required property string label
        required property string detail
        required property string icon
        property bool checked: false
        signal detailsRequested

        Layout.fillWidth: true
        Layout.minimumWidth: 0
        implicitWidth: 180
        implicitHeight: 62
        radius: Tokens.corner.lg
        color: checked ? Colors.selection.item.background : Colors.surface.control
        border.color: activeFocus ? Colors.focus.ring : checked ? Colors.selection.item.indicator : Colors.border.subtle
        border.width: activeFocus ? Tokens.stroke.focus : Tokens.stroke.border
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: label
        Accessible.description: detail
        Accessible.onPressAction: detailsRequested()
        Keys.onSpacePressed: detailsRequested()
        Keys.onReturnPressed: detailsRequested()

        Ui.HoverBackground {
            anchors.margins: tile.border.width
            hovered: area.containsMouse
            radius: tile.radius - tile.border.width
            color: Colors.withAlpha(Colors.content.primary, 0.06)
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space.md
            spacing: Tokens.space.md

            Ui.DetailRow {
                Layout.fillWidth: true
                icon: tile.icon
                title: tile.label
                subtitle: tile.detail
            }
            Ui.Icon {
                icon: Icons.caretRight
                size: Tokens.icon.md
                color: Colors.content.secondary
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.detailsRequested()
        }
    }

    component LevelControl: RowLayout {
        id: level
        required property string label
        required property real value
        required property string icon
        property bool canToggle: false
        signal moved(real value)
        signal toggled

        Layout.fillWidth: true
        spacing: Tokens.space.md

        Ui.Icon {
            visible: !level.canToggle
            icon: level.icon
            size: Tokens.icon.lg
            color: Colors.content.primary
        }
        Ui.Button {
            visible: level.canToggle
            icon: level.icon
            variant: Ui.Button.Ghost
            implicitWidth: 29
            implicitHeight: 32
            toolTip: "ミュートを切り替え"
            onClicked: level.toggled()
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Ui.SectionLabel {
                text: level.label
            }
            Ui.Slider {
                Layout.fillWidth: true
                implicitHeight: 18
                Accessible.name: level.label
                value: level.value
                onMoved: value => level.moved(value)
            }
        }
        Text {
            font.weight: Tokens.font.weight.regular
            Layout.preferredWidth: 39
            horizontalAlignment: Text.AlignRight
            text: level.enabled ? Math.round(level.value * 100) + "%" : "—"
            color: Colors.content.secondary
            font.family: Tokens.font.family.ui
            font.pixelSize: Tokens.font.size.label
        }
    }

    ColumnLayout {
        id: content
        width: root.width
        spacing: Tokens.space.base

        GridLayout {
            Layout.fillWidth: true
            columns: root.width >= 330 ? Tokens.stroke.focus : Tokens.stroke.border
            columnSpacing: Tokens.space.md
            rowSpacing: Tokens.space.md

            QuickTile {
                label: "Wi-Fi"
                icon: Icons.wifiHigh
                detail: !NetworkService.isWifiEnabled ? "オフ" : (NetworkService.activeNetwork?.name ?? "未接続")
                checked: NetworkService.isWifiEnabled
                onDetailsRequested: root.openPage("network")
            }
            QuickTile {
                label: "Bluetooth"
                icon: Icons.bluetooth
                detail: !BluetoothService.available ? "機器なし" : BluetoothService.enabled ? (root.connectedBluetoothCount > 0 ? root.connectedBluetoothCount + " 台接続済み" : "オン") : "オフ"
                checked: BluetoothService.enabled
                onDetailsRequested: root.openPage("bluetooth")
            }
            QuickTile {
                label: "おやすみモード"
                icon: Icons.moon
                detail: NotificationService.dnd ? "オン" : NotificationService.history.count + " 件の通知"
                checked: NotificationService.dnd
                onDetailsRequested: root.openNotifications()
            }
            QuickTile {
                label: "夜間モード"
                icon: Icons.sun
                detail: AppearanceService.canSetNight ? (checked ? "オン" : "オフ") : "wlsunset が必要"
                checked: AppearanceService.nightEnabled
                onDetailsRequested: Actions.trigger("control-center.settings", root.outputName, "display")
            }
        }

        Ui.PanelCard {
            LevelControl {
                label: VolumeService.muted ? "音量 · ミュート" : "音量"
                icon: VolumeService.muted ? Icons.volumeMuted : Icons.volumeHigh
                value: VolumeService.volume
                enabled: VolumeService.sink !== null
                canToggle: true
                onToggled: VolumeService.toggleMute()
                onMoved: value => VolumeService.setVolume(value)
            }
            LevelControl {
                label: "明るさ"
                icon: Icons.sun
                value: BrightnessService.displayBrightness
                enabled: BrightnessService.initialized
                onMoved: value => BrightnessService.setBrightness(value)
            }
        }

        Loader {
            Layout.fillWidth: true
            active: SettingsService.showMediaInfo && MediaService.players.length > 0
            visible: active
            sourceComponent: MediaControl {
                compact: true
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: root.width < 400 ? 2 : 4
            columnSpacing: Tokens.space.sm
            rowSpacing: Tokens.space.sm

            Ui.Button {
                Layout.fillWidth: true
                text: "スクショ"
                labelSize: 11
                horizontalPadding: Tokens.space.sm
                onClicked: Actions.trigger("screen.screenshot", outputName, "")
            }
            Ui.Button {
                Layout.fillWidth: true
                text: RecorderService.recording ? "録画を停止" : "画面録画"
                labelSize: 11
                horizontalPadding: Tokens.space.sm
                enabled: RecorderService.recording || !RecorderService.busy
                onClicked: RecorderService.toggle(root.outputName)
            }
            Ui.Button {
                Layout.fillWidth: true
                text: "コピー履歴"
                labelSize: 11
                horizontalPadding: Tokens.space.sm
                onClicked: ClipboardHistoryService.openOnOutput(root.outputName, "")
            }
            Ui.Button {
                Layout.fillWidth: true
                text: "集中タイマー"
                labelSize: 11
                horizontalPadding: Tokens.space.sm
                onClicked: root.openPage("focus")
            }
        }

        Ui.MarqueeText {
            font.weight: Tokens.font.weight.regular
            Layout.fillWidth: true
            visible: RecorderService.status !== ""
            text: RecorderService.status
            font.family: Tokens.font.family.ui
            font.pixelSize: Tokens.font.size.label
            color: Colors.content.secondary
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Colors.border.subtle
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.xs

            Ui.IconLabel {
                visible: root.battery?.isPresent ?? false
                icon: Icons.batteryFull
                text: Math.round((root.battery?.percentage ?? 0) * 100) + "%"
            }
            Ui.SectionLabel {
                visible: (root.battery?.isPresent ?? false) && UPower.onBattery && (root.battery?.timeToEmpty ?? 0) >= 60
                text: {
                    const minutes = Math.floor((root.battery?.timeToEmpty ?? 0) / 60);
                    return minutes >= 60 ? "残り約 " + Math.floor(minutes / 60) + " 時間 " + minutes % 60 + " 分" : "残り約 " + minutes + " 分";
                }
            }
            Item {
                Layout.fillWidth: true
            }

            Ui.Button {
                icon: Icons.cpu
                toolTip: "システムモニター"
                variant: Ui.Button.Ghost
                onClicked: root.openPage("monitor")
            }
            Ui.Button {
                icon: Icons.lock
                toolTip: "ロック"
                variant: Ui.Button.Ghost
                onClicked: {
                    ControlCenterService.close();
                    PowerService.lock();
                }
            }
            Ui.Button {
                id: powerButton
                icon: Icons.power
                toolTip: "電源"
                variant: Ui.Button.Ghost
                onClicked: {
                    PowerService.toggleAt(root.outputName, powerButton);
                    ControlCenterService.close();
                }
            }
        }
    }
}

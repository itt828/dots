pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import qs.core.ui.foundations
import qs.core.ui.components as Ui

ColumnLayout {
    id: root

    required property var bluetoothService
    readonly property var connected: bluetoothService.devices.filter(device => device.connected)
    readonly property var paired: bluetoothService.devices.filter(device => device.paired && !device.connected)
    readonly property var nearby: bluetoothService.devices.filter(device => !device.paired && !device.connected && !device.blocked)
    readonly property string prompt: bluetoothService.prompt

    spacing: Tokens.space.base
    onVisibleChanged: {
        if (!visible)
            bluetoothService.cancelPairing();
    }

    component DeviceRow: Ui.DetailRow {
        id: entry

        required property var modelData
        readonly property bool busy: modelData.pairing || root.bluetoothService.pairingDevice === modelData
        title: modelData.name || modelData.deviceName || modelData.address
        subtitle: (modelData.connected ? "接続済み" : modelData.paired ? "登録済み" : "ペアリング可能") + (modelData.batteryAvailable ? " · バッテリー " + Math.round(modelData.battery * 100) + "%" : "")
        icon: Icons.bluetooth

        Ui.Button {
            text: entry.busy ? "処理中…" : entry.modelData.connected ? "切断" : entry.modelData.paired ? "接続" : "ペアリング"
            implicitHeight: 30
            horizontalPadding: Tokens.space.md
            enabled: !entry.busy && !root.bluetoothService.pairing
            onClicked: {
                const device = entry.modelData;
                if (device.connected)
                    device.disconnect();
                else if (device.paired)
                    device.connect();
                else
                    root.bluetoothService.pair(device);
            }
        }
    }

    Ui.PanelCard {
        Ui.DetailRow {
            title: "Bluetooth"
            icon: Icons.bluetooth
            subtitle: !root.bluetoothService.available ? "アダプターが見つかりません" : root.bluetoothService.enabled ? "オン" : "オフ"

            Ui.Switch {
                Accessible.name: "Bluetooth"
                enabled: root.bluetoothService.available
                checked: root.bluetoothService.enabled
                onToggled: checked => root.bluetoothService.setEnabled(checked)
            }
        }
    }

    Ui.SectionLabel {
        visible: root.bluetoothService.enabled
        text: "接続済み"
    }
    Ui.PanelCard {
        visible: root.bluetoothService.enabled
        highlighted: root.connected.length > 0

        Ui.SectionLabel {
            visible: root.connected.length === 0
            text: "接続中のデバイスはありません"
        }
        Repeater {
            model: root.connected
            DeviceRow {}
        }
    }

    Ui.SectionLabel {
        visible: root.bluetoothService.enabled && root.paired.length > 0
        text: "登録済み"
    }
    Ui.PanelCard {
        visible: root.bluetoothService.enabled && root.paired.length > 0

        Repeater {
            model: root.paired
            DeviceRow {}
        }
    }

    RowLayout {
        visible: root.bluetoothService.enabled
        Layout.fillWidth: true

        Ui.SectionLabel {
            Layout.fillWidth: true
            text: "近くのデバイス"
        }
        Ui.Button {
            text: root.bluetoothService.discovering ? "スキャンを停止" : "スキャン"
            implicitHeight: 30
            horizontalPadding: Tokens.space.md
            onClicked: root.bluetoothService.setDiscovering(!root.bluetoothService.discovering)
        }
    }
    Ui.PanelCard {
        visible: root.bluetoothService.enabled

        Ui.SectionLabel {
            visible: root.nearby.length === 0
            text: root.bluetoothService.discovering ? "近くのデバイスを検索中…" : "近くに未登録の機器はありません"
        }
        Repeater {
            model: root.nearby
            DeviceRow {}
        }

        ColumnLayout {
            id: request
            visible: root.bluetoothService.pairing
            Layout.fillWidth: true
            spacing: Tokens.space.md

            Ui.DetailRow {
                title: root.bluetoothService.pairingDevice?.name ?? "Bluetooth"
                subtitle: {
                    switch (root.prompt) {
                    case "confirm":
                        return "接続先の番号と一致することを確認してください";
                    case "display":
                        return "接続先にこの番号を入力してください";
                    case "pin":
                        return "接続先の PIN を入力してください";
                    case "passkey":
                        return "接続先のパスキーを入力してください";
                    case "authorize":
                        return "この機器のペアリングを許可しますか";
                    default:
                        return "ペアリング中…";
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    font.weight: Tokens.font.weight.regular
                    visible: root.bluetoothService.pairingCode !== ""
                    text: root.bluetoothService.pairingCode
                    font.family: Tokens.font.family.mono
                    font.pixelSize: Tokens.font.size.heading
                    color: Colors.content.primary
                }
                Controls.TextField {
                    id: passkey
                    font: Tokens.font.body
                    visible: root.prompt === "pin" || root.prompt === "passkey"
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    placeholderText: root.prompt === "pin" ? "PIN" : "パスキー"
                    Accessible.name: placeholderText
                    maximumLength: root.prompt === "pin" ? 16 : 6
                    inputMethodHints: root.prompt === "pin" ? Qt.ImhSensitiveData : Qt.ImhDigitsOnly | Qt.ImhSensitiveData
                    onVisibleChanged: {
                        if (visible)
                            forceActiveFocus();
                        else
                            clear();
                    }
                    onAccepted: if (entryAccept.enabled)
                        root.bluetoothService.answer(text)
                }
                Item {
                    visible: !passkey.visible
                    Layout.fillWidth: true
                }
                Ui.Button {
                    text: "キャンセル"
                    implicitHeight: 30
                    horizontalPadding: Tokens.space.sm
                    onClicked: root.bluetoothService.cancelPairing()
                }
                Ui.Button {
                    id: entryAccept
                    visible: ["pin", "passkey", "confirm", "authorize"].includes(root.prompt)
                    enabled: !passkey.visible || (root.prompt === "pin" ? passkey.length > 0 : /^[0-9]{1,6}$/.test(passkey.text))
                    text: passkey.visible ? "送信" : "許可"
                    variant: Ui.Button.Primary
                    implicitHeight: 30
                    horizontalPadding: Tokens.space.md
                    onClicked: root.bluetoothService.answer(passkey.visible ? passkey.text : true)
                }
            }
        }
    }

    Ui.SectionLabel {
        visible: !root.bluetoothService.pairing && root.bluetoothService.pairingStatus !== ""
        text: root.bluetoothService.pairingStatus
    }
}

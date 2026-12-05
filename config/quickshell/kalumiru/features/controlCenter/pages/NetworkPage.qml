pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Quickshell.Networking
import qs.core.ui.foundations
import qs.core.ui.components as Ui

ColumnLayout {
    id: root

    required property var networkService
    property var passwordNetwork: null
    property var attemptNetwork: null
    property string connectionError: ""
    readonly property var connectedNetwork: networkService.activeNetwork
    readonly property var otherNetworks: networkService.availableNetworks.filter(network => !network.connected && network.name).sort((a, b) => (Number(b.known) - Number(a.known)) || (b.signalStrength - a.signalStrength))

    spacing: Tokens.space.base

    function label(network: var): string {
        let protection = "保護あり";
        if (network.security === WifiSecurityType.Open)
            protection = "オープン";
        else if (network.security === WifiSecurityType.Owe)
            protection = "暗号化";
        else if (network.security === WifiSecurityType.Sae)
            protection = "WPA3";
        else if (network.security === WifiSecurityType.Wpa2Psk)
            protection = "WPA2";
        return (network.known && !network.connected ? "保存済み · " : "") + protection + " · " + Math.round(network.signalStrength * 100) + "%";
    }

    function requestConnect(network: var): void {
        connectionError = "";
        attemptNetwork = network;
        if (!network.known && supportsPassword(network)) {
            passwordNetwork = network;
            return;
        }
        passwordNetwork = null;
        network.connect();
    }

    function supportsPassword(network: var): bool {
        return [WifiSecurityType.Wpa2Psk, WifiSecurityType.WpaPsk, WifiSecurityType.Sae, WifiSecurityType.StaticWep].includes(network.security);
    }

    onVisibleChanged: {
        if (visible) {
            networkService.refreshVpn();
        } else {
            passwordNetwork = null;
            attemptNetwork = null;
            connectionError = "";
        }
    }

    Connections {
        target: root.attemptNetwork
        function onConnectionFailed(reason): void {
            root.connectionError = reason === ConnectionFailReason.NoSecrets ? "認証情報を確認してください" : "Wi-Fi に接続できませんでした";
            if (root.attemptNetwork && root.supportsPassword(root.attemptNetwork))
                root.passwordNetwork = root.attemptNetwork;
        }
        function onConnectedChanged(): void {
            if (root.attemptNetwork?.connected) {
                root.passwordNetwork = null;
                root.connectionError = "";
            }
        }
    }

    Ui.PanelCard {
        Ui.DetailRow {
            title: "Wi-Fi"
            icon: Icons.wifiHigh
            subtitle: !root.networkService.wifiAdapter ? "アダプターが見つかりません" : root.networkService.isWifiEnabled ? "オン" : "オフ"

            Ui.Switch {
                Accessible.name: "Wi-Fi"
                enabled: !!root.networkService.wifiAdapter
                checked: root.networkService.isWifiEnabled
                onToggled: checked => {
                    root.passwordNetwork = null;
                    root.attemptNetwork = null;
                    root.connectionError = "";
                    root.networkService.setWifiEnabled(checked);
                }
            }
        }
    }

    Ui.SectionLabel {
        visible: root.networkService.isWifiEnabled
        text: "接続中"
    }

    Ui.PanelCard {
        visible: root.networkService.isWifiEnabled
        highlighted: !!root.connectedNetwork

        Ui.DetailRow {
            title: root.connectedNetwork?.name ?? "未接続"
            icon: Icons.wifiHigh
            subtitle: root.connectedNetwork ? root.label(root.connectedNetwork) : ""

            Ui.Button {
                visible: !!root.connectedNetwork
                text: "切断"
                implicitHeight: 30
                horizontalPadding: Tokens.space.md
                enabled: !(root.connectedNetwork?.stateChanging ?? false)
                onClicked: root.connectedNetwork?.disconnect()
            }
        }
    }

    RowLayout {
        visible: root.networkService.isWifiEnabled && !!root.networkService.wifiAdapter
        Layout.fillWidth: true

        Ui.SectionLabel {
            Layout.fillWidth: true
            text: "利用可能なネットワーク"
        }
        Ui.Button {
            text: root.networkService.scanning ? "検索中…" : "再スキャン"
            implicitHeight: 30
            horizontalPadding: Tokens.space.md
            enabled: !root.networkService.scanning
            onClicked: root.networkService.rescan()
        }
    }

    Ui.PanelCard {
        visible: root.networkService.isWifiEnabled && !!root.networkService.wifiAdapter

        Ui.SectionLabel {
            visible: root.otherNetworks.length === 0
            text: "利用可能なネットワークが見つかりません"
        }

        Repeater {
            model: root.otherNetworks

            ColumnLayout {
                id: entry
                required property var modelData

                Layout.fillWidth: true
                spacing: Tokens.space.sm

                Ui.DetailRow {
                    title: entry.modelData.name
                    icon: entry.modelData.security === WifiSecurityType.Open || entry.modelData.security === WifiSecurityType.Owe ? Icons.wifiHigh : Icons.lock
                    subtitle: root.label(entry.modelData)

                    Ui.Button {
                        text: entry.modelData.stateChanging ? "接続中…" : "接続"
                        implicitHeight: 30
                        horizontalPadding: Tokens.space.md
                        enabled: !entry.modelData.stateChanging
                        highlighted: root.passwordNetwork === entry.modelData
                        onClicked: root.requestConnect(entry.modelData)
                    }
                }

                RowLayout {
                    id: prompt
                    visible: root.passwordNetwork === entry.modelData
                    Layout.fillWidth: true
                    onVisibleChanged: {
                        if (visible)
                            input.forceActiveFocus();
                        else
                            input.clear();
                    }

                    function connectWithPassword(): void {
                        if (!input.text)
                            return;
                        root.connectionError = "";
                        entry.modelData.connectWithPsk(input.text);
                        input.clear();
                    }

                    Controls.TextField {
                        id: input
                        font.pixelSize: Tokens.font.size.body
                        font.weight: Tokens.font.weight.regular
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        implicitHeight: 34
                        placeholderText: "Wi-Fi パスワード"
                        Accessible.name: placeholderText
                        echoMode: TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhHiddenText
                        font.family: Tokens.font.family.ui
                        onAccepted: prompt.connectWithPassword()
                        Keys.onEscapePressed: root.passwordNetwork = null
                    }

                    Ui.Button {
                        icon: Icons.x
                        toolTip: "パスワード入力をキャンセル"
                        implicitHeight: 30
                        variant: Ui.Button.Ghost
                        onClicked: root.passwordNetwork = null
                    }
                    Ui.Button {
                        text: "接続"
                        variant: Ui.Button.Primary
                        implicitHeight: 30
                        horizontalPadding: Tokens.space.md
                        enabled: input.length > 0 && !entry.modelData.stateChanging
                        onClicked: prompt.connectWithPassword()
                    }
                }
            }
        }
    }

    Ui.SectionLabel {
        readonly property string message: root.connectionError || root.networkService.lastScanError
        text: message
        color: Colors.status.error.foreground
        visible: message !== ""
    }

    Ui.SectionLabel {
        text: "その他の接続"
    }

    Ui.PanelCard {
        Ui.DetailRow {
            title: "有線接続"
            icon: Icons.network
            subtitle: root.networkService.wiredDevice?.name ?? (root.networkService.ethernet?.hasLink ? "接続待ち" : "ケーブル未接続")
        }

        Ui.DetailRow {
            visible: root.networkService.vpnProfiles.length === 0
            title: "VPN"
            subtitle: "登録済みの VPN はありません"
        }

        Repeater {
            model: root.networkService.vpnProfiles

            Ui.DetailRow {
                id: vpn
                required property var modelData
                title: modelData.name
                subtitle: modelData.active ? "VPN · 接続済み" : "VPN · 未接続"

                Ui.Switch {
                    Accessible.name: "VPN " + vpn.modelData.name
                    checked: vpn.modelData.active
                    enabled: !root.networkService.vpnBusy
                    onToggled: root.networkService.toggleVpn(vpn.modelData)
                }
            }
        }

        Ui.SectionLabel {
            visible: root.networkService.vpnError !== ""
            text: root.networkService.vpnError
            color: Colors.status.error.foreground
        }
    }

    Timer {
        interval: 5000
        running: root.visible
        repeat: true
        onTriggered: root.networkService.refreshVpn()
    }
}

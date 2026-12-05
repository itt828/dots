import qs.core.ui.foundations
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import QtQuick.Controls.Fusion
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import qs.core.ui.components as Ui

Rectangle {
    id: root
    required property LockService context
    readonly property var battery: UPower.devices.values.find(device => device.isLaptopBattery && device.isPresent) ?? null
    readonly property var mediaPlayer: Mpris.players.values.find(player => player.isPlaying && player.canTogglePlaying) ?? Mpris.players.values.find(player => player.canTogglePlaying) ?? null

    color: Colors.surface.inverse

    Rectangle {
        id: batteryPill

        visible: root.battery !== null
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Tokens.space.xxxl
        width: batteryLabel.implicitWidth + 24
        height: 36
        radius: Tokens.corner.xl
        readonly property bool lowBattery: root.battery !== null && root.battery.percentage < 0.2 && root.battery.state === UPowerDeviceState.Discharging
        color: lowBattery ? Colors.status.warning.background : Colors.withAlpha(Colors.content.onInverse, 0.12)

        Ui.IconLabel {
            id: batteryLabel
            anchors.centerIn: parent
            color: batteryPill.lowBattery ? Colors.status.warning.foreground : Colors.content.onInverse
            icon: {
                if (!root.battery)
                    return "";
                if (root.battery.state === UPowerDeviceState.Charging)
                    return Icons.batteryCharging;
                if (root.battery.percentage > 0.9)
                    return Icons.batteryFull;
                if (root.battery.percentage > 0.7)
                    return Icons.batteryHigh;
                if (root.battery.percentage > 0.3)
                    return Icons.batteryMedium;
                return Icons.batteryLow;
            }
            text: root.battery ? Math.round(root.battery.percentage * 100) + "% " + (root.battery.state === UPowerDeviceState.Charging ? "充電中" : root.battery.state === UPowerDeviceState.FullyCharged ? "満充電" : root.battery.state === UPowerDeviceState.Discharging ? "放電中" : "バッテリー") : ""
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Tokens.space.xxl * 2
        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: Tokens.motion.enter
            easing.type: Easing.OutCubic
        }

        // Clock
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 0

            Text {
                id: timeLabel
                font.weight: Tokens.font.weight.regular
                font.family: Tokens.font.family.ui
                Layout.alignment: Qt.AlignHCenter
                font.pixelSize: Tokens.font.size.clock
                color: Colors.content.onInverse
                verticalAlignment: Text.AlignVCenter

                text: Qt.formatTime(new Date(), "HH:mm")

                Timer {
                    running: true
                    repeat: true
                    interval: 1000
                    onTriggered: timeLabel.text = Qt.formatTime(new Date(), "HH:mm")
                }
            }

            Text {
                id: dateLabel
                font.weight: Tokens.font.weight.regular
                font.family: Tokens.font.family.ui
                Layout.alignment: Qt.AlignHCenter
                font.pixelSize: Tokens.font.size.display
                color: Colors.content.onInverse
                verticalAlignment: Text.AlignVCenter

                text: Qt.formatDate(new Date(), "dddd, MMMM d")

                Timer {
                    running: true
                    repeat: true
                    interval: 60000 // Update every minute
                    onTriggered: dateLabel.text = Qt.formatDate(new Date(), "dddd, MMMM d")
                }
            }
        }

        // Login Box
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.space.xl

            TextField {
                id: passwordBox

                font: Tokens.font.body
                implicitWidth: 300
                implicitHeight: 40
                padding: Tokens.space.base
                horizontalAlignment: TextInput.AlignHCenter

                background: Rectangle {
                    color: Colors.withAlpha(Colors.content.onInverse, 0.12)
                    radius: Tokens.corner.xxl
                    border.color: passwordBox.activeFocus ? Colors.focus.ringOnInverse : "transparent"
                    border.width: Tokens.stroke.focus
                }

                color: Colors.content.onInverse
                focus: true
                enabled: !root.context.unlockInProgress
                // Qt disables input-method support for read-only fields. Keep it off
                // on the lock surface and apply physical key presses directly.
                readOnly: true
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                Controls.ContextMenu.menu: null

                placeholderText: "Password"
                placeholderTextColor: Colors.content.onInverse

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        event.accepted = true;
                        root.context.tryUnlock(passwordBox.text);
                        return;
                    }

                    let start = passwordBox.selectionStart;
                    let end = passwordBox.selectionEnd;
                    let replacement = "";
                    const text = passwordBox.text;
                    if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
                        const surrogatePair = /[\uD800-\uDBFF][\uDC00-\uDFFF]/;
                        if (start === end && event.key === Qt.Key_Backspace && start > 0)
                            start -= surrogatePair.test(text.slice(Math.max(0, start - 2), start)) ? 2 : 1;
                        else if (start === end && event.key === Qt.Key_Delete && end < text.length)
                            end += surrogatePair.test(text.slice(end, end + 2)) ? 2 : 1;
                    } else {
                        const modifiers = event.modifiers;
                        const controlShortcut = (modifiers & Qt.ControlModifier) && !(modifiers & Qt.AltModifier);
                        if (controlShortcut || (modifiers & Qt.MetaModifier) || !event.text || /[\x00-\x1f\x7f-\x9f]/.test(event.text))
                            return;
                        replacement = event.text;
                    }

                    event.accepted = true;
                    passwordBox.text = text.slice(0, start) + replacement + text.slice(end);
                    passwordBox.cursorPosition = Math.min(start + replacement.length, passwordBox.length);
                }

                onTextChanged: root.context.currentText = this.text

                Connections {
                    target: root.context
                    function onCurrentTextChanged() {
                        if (passwordBox.text !== root.context.currentText)
                            passwordBox.text = root.context.currentText;
                    }
                }
            }

            Rectangle {
                visible: root.context.showFailure
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: failureLabel.implicitWidth + 12
                implicitHeight: failureLabel.implicitHeight + 6
                color: Colors.status.error.background
                radius: Tokens.corner.sm

                Text {
                    id: failureLabel

                    font.weight: Tokens.font.weight.regular
                    anchors.centerIn: parent
                    text: "Incorrect password"
                    color: Colors.status.error.foreground
                    font.family: Tokens.font.family.ui
                    font.pixelSize: Tokens.font.size.body
                }
            }
        }

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 156
            implicitHeight: 44
            radius: height / 2
            color: Colors.surface.panel
            opacity: root.mediaPlayer ? 1 : 0.5

            RowLayout {
                anchors.centerIn: parent
                spacing: Tokens.space.md

                Ui.Icon {
                    icon: root.mediaPlayer && root.mediaPlayer.isPlaying ? Icons.mediaPause : Icons.mediaPlay
                    size: Tokens.icon.md
                    color: Colors.content.primary
                }

                Text {
                    font.weight: Tokens.font.weight.regular
                    text: root.mediaPlayer ? (root.mediaPlayer.isPlaying ? "一時停止" : "再生") : "メディアなし"
                    color: Colors.content.primary
                    font.family: Tokens.font.family.ui
                    font.pixelSize: Tokens.font.size.body
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: root.mediaPlayer !== null
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    root.mediaPlayer.togglePlaying();
                    passwordBox.forceActiveFocus();
                }
            }
        }
    }
}

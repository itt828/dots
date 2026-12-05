pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Notifications
import qs.core.ui.foundations
import qs.core.ui.components as Ui
import qs.core.services
Ui.PopupSurface {
    id: root

    property var notification
    property bool isPopup: true
    animated: isPopup
    entryX: Tokens.motion.toastSlide
    entryY: -4
    closedScale: 0.975

    property bool countdownVisible: true
    readonly property int duration: {
        const timeout = notification?.expireTimeout ?? -1;
        if (timeout === 0 || (timeout < 0 && notification?.urgency === NotificationUrgency.Critical))
            return 0;
        return timeout > 0 ? timeout : SettingsService.notificationTimeout;
    }
    property real remaining: duration
    readonly property bool paused: hoverArea.containsMouse || containsFocus(Window.window?.activeFocusItem ?? null)

    function containsFocus(item: Item): bool {
        while (item) {
            if (item === root)
                return true;
            item = item.parent;
        }
        return false;
    }

    onDurationChanged: remaining = duration

    property string appName: (notification && notification.appName) ? notification.appName : "System"
    property string summary: (notification && notification.summary) ? notification.summary : ""
    property string body: (notification && notification.body) ? notification.body : ""
    property string appIconSource: ""
    property string iconSource: ""
    property string imageSource: ""

    width: 300
    implicitHeight: Math.min(content.implicitHeight + 28, 440)
    height: implicitHeight
    color: isPopup ? Colors.surface.floating : Colors.surface.inset
    radius: Tokens.corner.xl
    border.color: Colors.withAlpha(Colors.border.subtle, Tokens.material.floatingBorderOpacity)
    border.width: Tokens.stroke.border
    clip: true

    signal closed

    function resolveIcon(icon, fallback) {
        if (!icon)
            return fallback ? resolveIcon(fallback) : "";
        if (icon.indexOf("/") >= 0 || icon.indexOf("file://") >= 0 || icon.indexOf("image://") >= 0)
            return icon;
        return Quickshell.iconPath(icon, fallback || "");
    }

    Timer {
        id: countdown
        property real lastTick: 0

        interval: 50
        running: root.ready && root.shown && root.isPopup && root.duration > 0 && root.countdownVisible && !root.paused
        repeat: true
        onRunningChanged: if (running)
            lastTick = Date.now()
        onTriggered: {
            const now = Date.now();
            root.remaining = Math.max(0, root.remaining - Math.max(0, now - lastTick));
            lastTick = now;
            if (root.remaining === 0)
                root.closed();
        }
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: Tokens.space.lg
        spacing: Tokens.space.md
        RowLayout {
            id: layout
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tokens.space.base

            Rectangle {
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                radius: Tokens.corner.md
                color: "transparent"

                Image {
                    id: iconImage
                    anchors.fill: parent
                    source: root.appIconSource ? resolveIcon(root.appIconSource) : root.iconSource ? resolveIcon(root.iconSource) : ""
                    fillMode: Image.PreserveAspectFit
                    onStatusChanged: if (status == Image.Error)
                        visible = false
                }

                Ui.Icon {
                    anchors.centerIn: parent
                    icon: Icons.bell
                    size: Tokens.icon.lg
                    color: Colors.status.info.foreground
                    visible: iconImage.status == Image.Error || iconImage.source == "" || iconImage.status == Image.Null
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: Tokens.space.xxs

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        font.weight: Tokens.font.weight.regular
                        color: Colors.content.primary
                        textFormat: Text.PlainText
                        font.family: Tokens.font.family.ui
                        text: root.appName
                        font.pixelSize: Tokens.font.size.caption
                        opacity: 0.7
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        elide: Text.ElideRight
                    }

                    Ui.Button {
                        icon: Icons.x
                        implicitWidth: 24
                        implicitHeight: 24
                        variant: Ui.Button.Ghost
                        toolTip: "通知を閉じる"
                        Accessible.name: toolTip
                        onClicked: root.closed()
                    }
                }

                Ui.MarqueeText {
                    color: Colors.content.primary
                    textFormat: Text.PlainText
                    font.family: Tokens.font.family.ui
                    text: root.summary
                    font.weight: Tokens.font.weight.bold
                    font.pixelSize: Tokens.font.size.body
                    Layout.fillWidth: true
                }

                Ui.MarqueeText {
                    font.weight: Tokens.font.weight.regular
                    color: Colors.content.primary
                    textFormat: Text.PlainText
                    font.family: Tokens.font.family.ui
                    text: root.body
                    font.pixelSize: Tokens.font.size.label
                    wrapMode: Text.Wrap
                    maximumLineCount: root.isPopup ? 4 : 12
                    Layout.fillWidth: true
                    opacity: 0.9
                }

                Flow {
                    id: actionFlow

                    Layout.fillWidth: true
                    Layout.preferredHeight: implicitHeight
                    spacing: Tokens.space.sm
                    Repeater {
                        model: root.notification ? root.notification.actions : []
                        delegate: Ui.Button {
                            required property var modelData
                            text: modelData.text
                            maximumTextWidth: Math.max(0, actionFlow.width - horizontalPadding * 2)
                            onClicked: {
                                modelData.invoke();
                                root.closed();
                            }
                        }
                    }
                }

                Rectangle {
                    visible: root.imageSource != ""
                    Layout.fillWidth: true
                    Layout.preferredHeight: 120
                    Layout.topMargin: Tokens.space.xs
                    radius: Tokens.corner.sm
                    clip: true
                    color: "transparent"

                    Image {
                        anchors.fill: parent
                        source: root.imageSource
                        fillMode: Image.PreserveAspectCrop
                    }
                }
            }
        }

        Ui.ProgressBar {
            visible: root.isPopup && root.duration > 0
            Layout.fillWidth: true
            to: root.duration
            value: root.remaining
            animationDuration: Tokens.motion.enabled && !root.paused ? countdown.interval : 0
            animationEasing: Easing.Linear
            opacity: root.paused ? 0.65 : 1
            Accessible.role: Accessible.ProgressBar
            Accessible.name: "通知が消えるまでの残り時間"
        }
    }

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.ui.foundations
import qs.ui.components as Ui
import qs.platform
import qs.features.controlCenter
Scope {
    id: root

    property bool active: false
    property string title: ""
    property string detail: ""
    property string icon: ""
    property real value: 0
    property bool showLevel: true

    property var previousSink: null
    property var previousSource: null
    property real previousVolume: NaN
    property real previousSourceVolume: NaN
    property bool previousMuted: true
    property bool previousSourceMuted: true
    property double sinkChangedAt: 0
    property double sourceChangedAt: 0

    Component.onCompleted: {
        previousSink = VolumeService.sink;
        previousSource = VolumeService.source;
        previousVolume = VolumeService.volume;
        previousSourceVolume = VolumeService.sourceVolume;
        previousMuted = VolumeService.muted;
        previousSourceMuted = VolumeService.sourceMuted;
        sinkChangedAt = Date.now();
        sourceChangedAt = Date.now();
    }

    function show(title, detail, icon, value, showLevel) {
        if (ControlCenterService.visible)
            return;
        root.title = title;
        root.detail = detail;
        root.icon = icon;
        root.value = value;
        root.showLevel = showLevel;
        root.active = true;
        hideTimer.restart();
    }

    function outputIcon() {
        if (VolumeService.muted)
            return Icons.volumeMuted;
        if (VolumeService.volume > 0.45)
            return Icons.volumeHigh;
        if (VolumeService.volume > 0)
            return Icons.volumeMedium;
        return Icons.volumeLow;
    }

    Timer {
        id: hideTimer
        interval: 2000
        onTriggered: root.active = false
    }

    Connections {
        target: VolumeService

        function onSinkChanged() {
            const oldSink = root.previousSink;
            root.sinkChangedAt = Date.now();
            if (VolumeService.sink) {
                root.previousSink = VolumeService.sink;
            }
            if (oldSink && VolumeService.sink && oldSink !== VolumeService.sink)
                root.show("出力デバイス", VolumeService.sinkName, root.outputIcon(), VolumeService.volume, false);
        }

        function onSourceChanged() {
            const oldSource = root.previousSource;
            root.sourceChangedAt = Date.now();
            if (VolumeService.source) {
                root.previousSource = VolumeService.source;
            }
            if (oldSource && VolumeService.source && oldSource !== VolumeService.source)
                root.show("入力デバイス", VolumeService.sourceName, Icons.microphone, VolumeService.sourceVolume, false);
        }

        function onVolumeChanged() {
            const oldVolume = root.previousVolume;
            root.previousVolume = VolumeService.volume;
            if (!isNaN(oldVolume) && VolumeService.sink && Date.now() - root.sinkChangedAt > 500)
                root.show("音量", VolumeService.sinkName, root.outputIcon(), VolumeService.volume, true);
        }

        function onMutedChanged() {
            const oldMuted = root.previousMuted;
            root.previousMuted = VolumeService.muted;
            if (VolumeService.sink && oldMuted !== VolumeService.muted && Date.now() - root.sinkChangedAt > 500)
                root.show(VolumeService.muted ? "ミュート" : "音量", VolumeService.sinkName, root.outputIcon(), VolumeService.volume, true);
        }

        function onSourceVolumeChanged() {
            const oldVolume = root.previousSourceVolume;
            root.previousSourceVolume = VolumeService.sourceVolume;
            if (!isNaN(oldVolume) && VolumeService.source && Date.now() - root.sourceChangedAt > 500)
                root.show("マイク音量", VolumeService.sourceName, VolumeService.sourceMuted ? Icons.microphoneSlash : Icons.microphone, VolumeService.sourceVolume, true);
        }

        function onSourceMutedChanged() {
            const oldMuted = root.previousSourceMuted;
            root.previousSourceMuted = VolumeService.sourceMuted;
            if (VolumeService.source && oldMuted !== VolumeService.sourceMuted && Date.now() - root.sourceChangedAt > 500)
                root.show(VolumeService.sourceMuted ? "マイクミュート" : "マイク音量", VolumeService.sourceName, VolumeService.sourceMuted ? Icons.microphoneSlash : Icons.microphone, VolumeService.sourceVolume, true);
        }
    }

    Connections {
        target: BrightnessService

        function onBrightnessChanged() {
            if (BrightnessService.initialized)
                root.show("明るさ", "", Icons.sunDim, BrightnessService.brightness, true);
        }
    }

    Variants {
        model: Quickshell.screens.filter(screen => SettingsService.targetScreens.length === 0 || SettingsService.targetScreens.includes(screen.name))

        PanelWindow {
            id: osdWindow
            required property var modelData

            screen: modelData
            // Item.visible inherits the window's visibility; use popup state instead.
            visible: osdContent.shown || osdContent.reveal > 0
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "kalumiru:osd"
            BackgroundEffect.blurRegion: Region {
                item: osdContent.blurActive ? osdContent : null
                radius: Tokens.corner.xxl
            }
            implicitWidth: 320 + Tokens.shadow.window.padding * 2
            implicitHeight: 94 + Tokens.shadow.window.padding * 2

            anchors {
                bottom: true
            }
            margins {
                bottom: 64 - Tokens.shadow.window.padding
            }

            mask: Region {
                item: null
            }

            Ui.WindowShadow {
                surface: osdContent
            }

            Ui.PopupSurface {
                id: osdContent
                shown: root.active
                transformOrigin: Item.Bottom
                entryX: 0
                entryY: 12
                anchors.fill: parent
                anchors.margins: Tokens.shadow.window.padding
                color: Colors.withAlpha(Colors.surface.floating, Tokens.material.floatingOpacity)
                radius: Tokens.corner.xxl
                border.color: Colors.withAlpha(Colors.border.subtle, Tokens.material.floatingBorderOpacity)
                border.width: Tokens.stroke.border

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: Tokens.space.xl
                    spacing: Tokens.space.lg

                    Ui.Icon {
                        icon: root.icon
                        size: Tokens.icon.xl
                        color: Colors.progress.fill
                        Layout.preferredWidth: 32
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.space.xs

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Tokens.space.md

                            Text {
                                text: root.title
                                font.family: Tokens.font.family.ui
                                font.pixelSize: Tokens.font.size.body
                                font.weight: Tokens.font.weight.bold
                                color: Colors.content.primary
                            }

                            Item {
                                Layout.fillWidth: true
                            }

                            Text {
                                font.weight: Tokens.font.weight.regular
                                visible: root.showLevel
                                text: Math.round(root.value * 100) + "%"
                                font.family: Tokens.font.family.ui
                                font.pixelSize: Tokens.font.size.body
                                color: Colors.content.primary
                            }
                        }

                        Ui.MarqueeText {
                            font.weight: Tokens.font.weight.regular
                            visible: root.detail !== ""
                            text: root.detail
                            font.family: Tokens.font.family.ui
                            font.pixelSize: Tokens.font.size.label
                            color: Colors.content.secondary
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            visible: root.showLevel
                            Layout.fillWidth: true
                            Layout.preferredHeight: 6
                            radius: Tokens.corner.xs
                            color: Colors.progress.track

                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, root.value))
                                Behavior on width {
                                    Ui.NumberAnimation {}
                                }
                                height: parent.height
                                radius: parent.radius
                                color: Colors.progress.fill
                            }
                        }
                    }
                }
            }
        }
    }
}

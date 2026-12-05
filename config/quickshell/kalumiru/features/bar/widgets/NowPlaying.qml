pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.core.ui.foundations
import qs.core.ui.components as Ui
import qs.core.services
Pill {
    id: root

    required property int availableWidth
    property var player: MediaService.barPlayer
    property bool mediaEnabled: SettingsService.barMedia
    signal trackActivated(string busName)
    readonly property bool playing: player?.playbackState === MprisPlaybackState.Playing

    readonly property int horizontalPadding: Tokens.space.md
    readonly property bool presenting: mediaEnabled && player !== null && availableWidth >= 152
    readonly property int fullWidth: Math.max(152, Math.min(324, availableWidth))
    readonly property string trackTitle: player?.trackTitle ?? ""
    readonly property string trackArtist: player?.trackArtist ?? ""
    readonly property url trackArt: player?.trackArtUrl ?? ""
    property string displayedTitle: ""
    property string displayedArtist: ""
    property url displayedArt: ""
    property real reveal: 0
    property real trackReveal: 1

    visible: presenting || reveal > 0
    implicitWidth: Math.round(fullWidth * Math.max(0, Math.min(1, reveal)))
    opacity: Math.max(0, Math.min(1, reveal))

    function updateTrack(): void {
        if (!trackTitle)
            return;
        if (Tokens.motion.enabled && reveal >= 0.95 && displayedTitle && (displayedTitle !== trackTitle || displayedArtist !== trackArtist)) {
            trackMotion.stop();
            trackReveal = 0;
            trackMotion.start();
        }
        displayedTitle = trackTitle;
        displayedArtist = trackArtist;
        displayedArt = trackArt;
    }

    function updateReveal(): void {
        const end = presenting ? 1 : 0;
        capsuleMotion.stop();
        if (!Tokens.motion.enabled || reveal === end) {
            reveal = end;
            return;
        }

        capsuleMotion.from = reveal;
        capsuleMotion.to = end;
        capsuleMotion.duration = presenting ? Tokens.motion.enter : Tokens.motion.exit;
        capsuleMotion.easing.type = presenting ? Easing.OutCubic : Easing.InCubic;
        capsuleMotion.start();
    }

    Component.onCompleted: {
        updateTrack();
        updateReveal();
    }
    onPresentingChanged: updateReveal()
    onTrackTitleChanged: Qt.callLater(updateTrack)
    onTrackArtistChanged: Qt.callLater(updateTrack)
    onTrackArtChanged: Qt.callLater(updateTrack)

    Connections {
        target: Tokens.motion
        function onEnabledChanged(): void {
            if (!Tokens.motion.enabled) {
                root.updateReveal();
                trackMotion.stop();
                root.trackReveal = 1;
            }
        }
    }

    Ui.NumberAnimation {
        id: capsuleMotion
        target: root
        property: "reveal"
    }

    Ui.NumberAnimation {
        id: trackMotion
        target: root
        property: "trackReveal"
        to: 1
        duration: Tokens.motion.normal
    }

    Item {
        anchors.fill: parent
        clip: true

        RowLayout {
            anchors.centerIn: parent
            width: root.fullWidth - 2 * root.horizontalPadding
            height: parent.height
            spacing: Tokens.space.xxs

            Item {
                id: track
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 0
                activeFocusOnTab: root.presenting
                Accessible.role: Accessible.Button
                Accessible.name: "再生中 " + (root.player?.trackTitle ?? "")
                Accessible.onPressAction: open()
                Keys.onReturnPressed: open()
                Keys.onSpacePressed: open()

                function open(): void {
                    if (!root.presenting || !root.player)
                        return;
                    root.trackActivated(root.player.dbusName);
                }

                RowLayout {
                    anchors.fill: parent
                    spacing: Tokens.space.md
                    opacity: 0.35 + 0.65 * root.trackReveal
                    transform: Translate {
                        y: (1 - root.trackReveal) * 6
                    }

                    Rectangle {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        radius: Tokens.corner.sm
                        color: Colors.surface.inset
                        clip: true

                        Image {
                            id: art
                            anchors.fill: parent
                            source: root.displayedArt
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        Ui.Icon {
                            anchors.centerIn: parent
                            icon: Icons.mediaMusic
                            size: Tokens.icon.sm
                            color: Colors.content.primary
                            visible: art.status !== Image.Ready
                        }
                    }

                    Ui.MarqueeText {
                        Layout.fillWidth: true
                        text: root.displayedTitle + (root.displayedArtist ? " · " + root.displayedArtist : "")
                        color: Colors.content.primary
                        font.family: Tokens.font.family.ui
                        font.pixelSize: Tokens.font.size.label
                        font.weight: Tokens.font.weight.semibold
                        textFormat: Text.PlainText
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: track.open()
                }
            }

            Ui.Button {
                icon: Icons.mediaPrev
                toolTip: "前の曲"
                variant: Ui.Button.Ghost
                implicitWidth: 27
                implicitHeight: 29
                enabled: root.player?.canGoPrevious ?? false
                onClicked: root.player?.previous()
            }
            Ui.Button {
                icon: root.playing ? Icons.mediaPause : Icons.mediaPlay
                toolTip: root.playing ? "一時停止" : "再生"
                variant: Ui.Button.Ghost
                implicitWidth: 27
                implicitHeight: 29
                enabled: MediaService.canChangePlayback(root.player)
                onClicked: MediaService.togglePlayback(root.player)
            }
            Ui.Button {
                icon: Icons.mediaNext
                toolTip: "次の曲"
                variant: Ui.Button.Ghost
                implicitWidth: 27
                implicitHeight: 29
                enabled: root.player?.canGoNext ?? false
                onClicked: root.player?.next()
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.ui.foundations
import qs.platform
import qs.features.controlCenter
Rectangle {
    id: root

    property int level: 0
    property int maxLevel: 0
    property bool available: false
    property bool busy: false

    Layout.fillWidth: true
    implicitHeight: 54
    radius: Tokens.corner.md
    color: Colors.surface.panel

    function refresh(): void {
        if (!readProcess.running)
            readProcess.running = true;
    }

    function toggle(): void {
        if (!available || busy)
            return;
        busy = true;
        setProcess.arguments = ["backlight", "keyboard-set", String((level + 1) % (maxLevel + 1))];
        setProcess.running = true;
    }

    readonly property BackendProcess readProcess: BackendProcess {
        arguments: ["backlight", "get", "keyboard"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim())
                    return;
                try {
                    const state = JSON.parse(text);
                    root.level = state.current;
                    root.maxLevel = state.maximum;
                    root.available = true;
                } catch (error) {
                    root.available = false;
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                root.available = false;
        }
    }

    readonly property BackendProcess setProcess: BackendProcess {
        onExited: (exitCode, exitStatus) => {
            root.busy = false;
            if (exitCode !== 0)
                console.warn("Could not set keyboard backlight:", exitCode);
            root.refresh();
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: ControlCenterService.visible
        onTriggered: root.refresh()
    }

    Connections {
        target: ControlCenterService
        function onVisibleChanged(): void {
            if (ControlCenterService.visible)
                root.refresh();
        }
    }

    Component.onCompleted: refresh()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.lg
        anchors.rightMargin: Tokens.space.lg

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.xxs

            Text {
                font.pixelSize: Tokens.font.size.body
                font.weight: Tokens.font.weight.regular
                text: "キーボードバックライト"
                color: Colors.content.primary
                font.family: Tokens.font.family.ui
            }

            Text {
                font.weight: Tokens.font.weight.regular
                text: "クリックで オフ → 弱 → 強 を切り替え"
                color: Colors.content.secondary
                font.family: Tokens.font.family.ui
                font.pixelSize: Tokens.font.size.label
            }
        }

        Text {
            font.pixelSize: Tokens.font.size.body
            font.weight: Tokens.font.weight.regular
            text: !root.available ? "利用不可" : root.level === 0 ? "オフ" : root.level === root.maxLevel ? "強" : "弱"
            color: root.available && root.level > 0 ? Colors.progress.fill : Colors.content.secondary
            font.family: Tokens.font.family.ui
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.available && !root.busy
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.toggle()
    }
}

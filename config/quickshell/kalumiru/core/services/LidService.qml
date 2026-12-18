pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.core.backend
import qs.core.settings

QtObject {
    id: root

    property bool lidClosed: false
    property bool stateKnown: false
    property int lidRevision: 0
    property bool clamshellActive: false
    property var switchedOffScreens: []
    property var pendingCommands: []

    function start(): void {
        if (!initialState.running) {
            initialState.observedRevision = lidRevision;
            initialState.running = true;
        }
    }

    function isInternalScreen(name: string): bool {
        return /^(eDP|LVDS|DSI)(-|$)/i.test(name);
    }

    function hasExternalScreen(): bool {
        return Quickshell.screens.some(screen => !isInternalScreen(screen.name));
    }

    function updateLidState(closed: bool): void {
        if (stateKnown && lidClosed === closed)
            return;
        stateKnown = true;
        lidClosed = closed;
        if (closed) {
            clamshellActive = false;
            if (!hasExternalScreen() || (SettingsService.loaded && !SettingsService.lidClamshellMode))
                SessionService.lock();
            offDelay.restart();
        } else {
            SessionService.cancelSuspend();
            offDelay.stop();
            suspendDelay.stop();
            clamshellActive = false;
            const screens = switchedOffScreens;
            switchedOffScreens = [];
            for (const name of screens)
                enqueueOutput(name, "on");
        }
    }

    function enqueueOutput(name: string, action: string): void {
        enqueueCommand(["niri", "output", name, action]);
    }

    function enqueueCommand(command: var): void {
        pendingCommands = pendingCommands.concat([command]);
        runNextCommand();
    }

    function runNextCommand(): void {
        if (outputProcess.running || pendingCommands.length === 0)
            return;
        outputProcess.arguments = pendingCommands[0];
        pendingCommands = pendingCommands.slice(1);
        outputProcess.running = true;
    }

    readonly property Timer offDelay: Timer {
        interval: 300
        onTriggered: {
            if (!root.lidClosed)
                return;
            if (!SettingsService.loaded) {
                root.offDelay.restart();
                return;
            }
            const clamshell = SettingsService.lidClamshellMode && root.hasExternalScreen();
            root.clamshellActive = clamshell;
            if (!clamshell) {
                SessionService.lock();
                root.suspendDelay.restart();
                return;
            }
            root.enterClamshell();
        }
    }

    readonly property Timer suspendDelay: Timer {
        interval: 500
        onTriggered: {
            if (root.lidClosed && !(SettingsService.lidClamshellMode && root.hasExternalScreen()))
                SessionService.suspend();
        }
    }

    function enterClamshell(): void {
        const screens = Quickshell.screens.map(screen => screen.name).filter(name => isInternalScreen(name) && !switchedOffScreens.includes(name));
        switchedOffScreens = switchedOffScreens.concat(screens);
        for (const name of screens)
            enqueueOutput(name, "off");
        enqueueCommand(["niri", "power-on-monitors"]);
    }

    function reconcilePolicy(): void {
        if (!lidClosed || offDelay.running)
            return;
        const clamshell = SettingsService.lidClamshellMode && hasExternalScreen();
        if (clamshell === clamshellActive)
            return;
        clamshellActive = clamshell;
        if (clamshell) {
            SessionService.cancelSuspend();
            suspendDelay.stop();
            enterClamshell();
        } else {
            SessionService.lock();
            suspendDelay.restart();
        }
    }

    readonly property Connections screenConnection: Connections {
        target: Quickshell
        function onScreensChanged(): void {
            root.reconcilePolicy();
        }
    }

    readonly property Connections settingsConnection: Connections {
        target: SettingsService
        function onLidClamshellModeChanged(): void {
            root.reconcilePolicy();
        }
    }

    readonly property BackendProcess outputProcess: BackendProcess {
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Niri output command failed:", command.join(" "), exitCode);
            root.runNextCommand();
        }
    }

    readonly property BackendProcess initialState: BackendProcess {
        property int observedRevision: -1
        arguments: ["lid", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim() || root.lidRevision !== root.initialState.observedRevision)
                    return;
                try {
                    const value = JSON.parse(text);
                    if (typeof value.closed === "boolean")
                        root.updateLidState(value.closed);
                } catch (error) {
                    console.warn("Invalid backend lid state:", error);
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Could not read lid state from UPower");
        }
    }

    readonly property BackendProcess monitor: BackendProcess {
        arguments: ["lid", "watch"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                try {
                    const value = JSON.parse(data.toString());
                    if (typeof value.closed === "boolean") {
                        root.lidRevision++;
                        root.updateLidState(value.closed);
                    }
                } catch (error) {
                    console.warn("Invalid backend lid event:", error);
                }
            }
        }
        onExited: root.restartMonitor.start()
    }

    readonly property Timer restartMonitor: Timer {
        interval: 1000
        onTriggered: {
            root.start();
            root.monitor.running = true;
        }
    }
}

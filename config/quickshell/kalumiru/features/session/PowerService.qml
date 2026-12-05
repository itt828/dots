pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.app
import qs.platform

QtObject {
    id: root

    readonly property bool visible: OverlayRouter.active === "power-menu"
    readonly property string outputName: visible ? OverlayRouter.output : ""
    property bool lockRequested: false
    property bool secure: false
    property bool suspendPending: false
    property point upperAnchor
    property point lowerAnchor

    function toggleAt(output: string, button: Item): void {
        if (visible && outputName === output) {
            close();
            return;
        }
        upperAnchor = button.mapToItem(null, button.width, 0);
        lowerAnchor = button.mapToItem(null, button.width, button.height);
        OverlayRouter.open("power-menu", output, "", "");
    }

    function close(): void {
        OverlayRouter.close("power-menu");
    }

    function lock(): void {
        OverlayRouter.close("");
        lockRequested = true;
    }

    function reportLock(locked: bool, confirmed: bool): void {
        secure = confirmed && locked;
        if (!locked && lockRequested) {
            lockRequested = false;
            cancelSuspend();
        }
        finishSuspend();
    }

    function unlock(): void {
        cancelSuspend();
        lockRequested = false;
    }

    function powerOff(): void {
        close();
        power.execute(["power", "poweroff"]);
    }

    function reboot(): void {
        close();
        power.execute(["power", "reboot"]);
    }

    function suspend(): void {
        suspendPending = true;
        lockTimeout.restart();
        lock();
        finishSuspend();
    }

    function finishSuspend(): void {
        if (!suspendPending || !secure)
            return;
        cancelSuspend();
        power.execute(["power", "suspend"]);
    }

    function cancelSuspend(): void {
        lockTimeout.stop();
        suspendPending = false;
    }

    function logout(): void {
        close();
        power.execute(["power", "logout"]);
    }

    readonly property BackendProcess power: BackendProcess {}
    readonly property Timer lockTimeout: Timer {
        interval: 5000
        onTriggered: {
            root.cancelSuspend();
            console.warn("Suspend skipped: the compositor did not confirm a secure lock");
        }
    }
}

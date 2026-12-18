pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.core.backend

QtObject {
    id: root

    signal locking()

    property bool lockRequested: false
    property bool secure: false
    property bool suspendPending: false

    function lock(): void {
        locking();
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
        power.execute(["power", "poweroff"]);
    }

    function reboot(): void {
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

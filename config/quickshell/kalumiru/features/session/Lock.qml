pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
Scope {
    Connections {
        target: PowerService
        function onLockRequestedChanged(): void {
            if (PowerService.lockRequested)
                LockService.reset();
        }
    }

    Connections {
        target: LockService
        function onUnlocked(): void {
            PowerService.unlock();
        }
    }

    WlSessionLock {
        id: lock

        locked: PowerService.lockRequested
        onLockedChanged: PowerService.reportLock(locked, secure)
        onSecureChanged: PowerService.reportLock(locked, secure)
        Component.onCompleted: PowerService.reportLock(locked, secure)

        surface: WlSessionLockSurface {
            LockSurface {
                anchors.fill: parent
                context: LockService
            }
        }
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core.services

Scope {
    Connections {
        target: SessionService
        function onLockRequestedChanged(): void {
            if (SessionService.lockRequested)
                LockService.reset();
        }
    }

    Connections {
        target: LockService
        function onUnlocked(): void {
            SessionService.unlock();
        }
    }

    WlSessionLock {
        id: lock

        locked: SessionService.lockRequested
        onLockedChanged: SessionService.reportLock(locked, secure)
        onSecureChanged: SessionService.reportLock(locked, secure)
        Component.onCompleted: SessionService.reportLock(locked, secure)

        surface: WlSessionLockSurface {
            LockSurface {
                anchors.fill: parent
                context: LockService
            }
        }
    }
}

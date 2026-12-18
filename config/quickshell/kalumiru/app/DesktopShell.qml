pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.app.dev
import qs.app.ipc
import qs.core.services
import qs.features.bar
import qs.features.controlCenter
import qs.features.notifications
import qs.features.osd
import qs.features.screenTools
import qs.features.search.clipboard
import qs.features.search.launcher
import qs.features.session

ShellRoot {
    Component.onCompleted: {
        DesktopThemeService.sync();
        LidService.start();
        ClipboardService.start();
    }

    ThemeBinding {}
    DebugWindow {}
    ControlCenterIpc {}
    SearchIpc {}
    ThemeIpc {}
    ClipboardIpc {}
    NotificationsIpc {}

    Bar {
        id: mainBar

        screens: Overlays.barScreens
        keyboardOutput: Overlays.controlCenter.output || Overlays.powerMenu.output
        onPageRequested: (output, page) => Overlays.controlCenter.open(output, { page })
        onSearchRequested: output => Overlays.launcher.toggle(output)
        onNotificationsRequested: output => Overlays.notifications.toggle(output)
        onPowerRequested: (output, anchor) => Overlays.powerMenu.toggle(output, { anchor })
    }

    ControlCenter {
        overlay: Overlays.controlCenter
        searchScopes: launcher.scopes
        toolList: ToolList {}
        onScreenshotRequested: ScreenTools.screenshot()
        popupTriggerRegion: screen => mainBar.popupTriggerRegion(screen)
        onNotificationsRequested: output => Overlays.notifications.open(output)
        onClipboardRequested: output => Overlays.clipboard.open(output)
        onSearchRequested: (output, scope) => Overlays.launcher.open(output, { scope })
        onPowerRequested: (output, anchor) => Overlays.powerMenu.toggle(output, { anchor })
    }

    Notifications {
        historyVisible: Overlays.notifications.visible
        controlCenterOutput: Overlays.controlCenter.output
    }
    NotificationPanel {
        overlay: Overlays.notifications
        popupTriggerRegion: screen => mainBar.popupTriggerRegion(screen)
        onSettingsRequested: output => Overlays.controlCenter.open(output, { page: "settings", section: "notifications" })
    }
    Osd {
        screens: Overlays.barScreens
        suppressed: Overlays.controlCenter.visible
    }
    Launcher {
        id: launcher

        overlay: Overlays.launcher
        onToolRequested: (action, output) => {
            if (Actions.trigger(action, output, ""))
                Overlays.launcher.close();
        }
    }
    ClipboardHistory {
        overlay: Overlays.clipboard
    }
    PowerMenu {
        overlay: Overlays.powerMenu
        popupTriggerRegion: screen => mainBar.popupTriggerRegion(screen)
    }
    Lock {}
    QrScanner {}
    Lens {}

    Connections {
        target: SessionService
        function onLocking(): void {
            Overlays.close();
        }
    }
    Connections {
        target: RecorderService
        function onRecordingRequested(): void {
            Overlays.controlCenter.close();
        }
    }
    Connections {
        target: LensService
        function onSelectingChanged(): void {
            if (LensService.selecting)
                Overlays.close();
        }
    }
    Connections {
        id: capture
        target: ScreenTools

        property var previousPanel: null

        function onScreenshotRequested(): void {
            Overlays.close();
        }
        function onPickerBusyChanged(): void {
            if (ScreenTools.pickerBusy)
                Overlays.close();
        }
        function onQrSelectingChanged(): void {
            if (ScreenTools.qrSelecting) {
                const previous = Overlays.suspend();
                capture.previousPanel = previous?.handle === Overlays.controlCenter ? previous : null;
            }
        }
        function onQrFinished(success: bool): void {
            if (!success)
                Overlays.restore(capture.previousPanel);
            capture.previousPanel = null;
        }
    }
}

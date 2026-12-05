pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.core.services

QtObject {
    readonly property var _controlCenterPages: ["home", "calendar", "monitor", "focus", "audio", "network", "bluetooth", "settings"]

    function trigger(action: string, output: string, section: string): bool {
        if (action.startsWith("control-center.")) {
            const page = action.slice("control-center.".length);
            if (!_controlCenterPages.includes(page))
                return false;
            Overlays.controlCenter.open(output, { page, section });
            return true;
        }
        switch (action) {
        case "notifications.history":
            Overlays.notifications.open(output);
            return true;
        case "screen.record":
            RecorderService.toggle(output);
            return true;
        case "screen.screenshot":
            ScreenTools.screenshot();
            return true;
        case "screen.lens":
            if (!LensService.canStartSelection)
                return false;
            LensService.startSelection();
            return true;
        case "screen.qr":
            ScreenTools.startQrSelection();
            return true;
        case "screen.color":
            ScreenTools.pickColor();
            return true;
        case "session.lock":
            SessionService.lock();
            return true;
        case "session.suspend":
            SessionService.suspend();
            return true;
        default:
            return false;
        }
    }
}

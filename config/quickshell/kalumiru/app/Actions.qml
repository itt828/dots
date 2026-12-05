pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.features.controlCenter
import qs.features.screenTools
import qs.features.session
import qs.features.notifications
QtObject {
    function trigger(action: string, output: string, section: string): bool {
        if (action.startsWith("control-center.")) {
            const page = action.slice("control-center.".length);
            if (!ControlCenterService.pages.includes(page))
                return false;
            ControlCenterService.openPage(page, output, section);
            return true;
        }
        switch (action) {
        case "notifications.history":
            NotificationService.openFor(output);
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
            OverlayRouter.close("");
            LensService.startSelection();
            return true;
        case "screen.qr":
            ScreenTools.startQrSelection();
            return true;
        case "screen.color":
            ScreenTools.pickColor();
            return true;
        case "session.lock":
            PowerService.lock();
            return true;
        case "session.suspend":
            PowerService.suspend();
            return true;
        default:
            return false;
        }
    }
}

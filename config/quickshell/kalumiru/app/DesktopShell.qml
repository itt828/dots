import QtQuick
import Quickshell
import qs.core.services
import qs.app.dev
import qs.features.bar
import qs.features.search.clipboard
import qs.features.controlCenter
import qs.features.screenTools
import qs.features.session
import qs.features.notifications
import qs.features.osd
import qs.features.search.launcher

ShellRoot {
    Component.onCompleted: {
        DesktopThemeService.sync();
        LidService.start();
        ClipboardService.start();
    }

    Bar {
        id: mainBar
    }
    ControlCenterIpc {}
    ControlCenter {
        searchScopes: SearchService.scopes
        popupTriggerRegion: screen => mainBar.popupTriggerRegion(screen)
    }
    Lock {}
    Notifications {}
    NotificationPanel {
        popupTriggerRegion: screen => mainBar.popupTriggerRegion(screen)
    }
    Osd {}
    DebugWindow {}
    QrScanner {}
    Lens {}
    Launcher {}
    SearchIpc {}
    ClipboardHistory {}
    ThemeIpc {}
    ClipboardIpc {}
    NotificationsIpc {}
    PowerMenu {
        popupTriggerRegion: screen => mainBar.popupTriggerRegion(screen)
    }
}

pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.app

QtObject {
    id: root

    readonly property var pages: ["home", "calendar", "monitor", "focus", "audio", "network", "bluetooth", "settings"]
    readonly property bool visible: OverlayRouter.active === "control-center"
    readonly property string visibleOutput: visible ? OverlayRouter.output : ""
    property string requestedPage: "home"
    property string settingsSection: "display"

    readonly property Connections routeConnection: Connections {
        target: OverlayRouter
        function onRouteChanged(): void {
            if (OverlayRouter.active === "control-center") {
                root.requestedPage = OverlayRouter.route.page;
                root.settingsSection = OverlayRouter.route.section || "display";
            }
        }
    }

    function openPage(page: string, output: string, section: string): void {
        if (pages.includes(page))
            OverlayRouter.open("control-center", output, page, section);
    }

    function navigate(page: string): void {
        openPage(page, visibleOutput, settingsSection);
    }

    function close(): void {
        OverlayRouter.close("control-center");
    }

    function toggle(output: string): void {
        if (visible && (!output || output === visibleOutput))
            close();
        else
            openPage("home", output, "");
    }
}

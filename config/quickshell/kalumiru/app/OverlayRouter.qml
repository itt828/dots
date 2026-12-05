pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.platform
QtObject {
    id: root

    property var route: ({ kind: "", output: "", page: "", section: "" })
    readonly property string active: route.kind
    readonly property string output: route.output
    readonly property var screens: Quickshell.screens
    readonly property var barScreens: screens.filter(screen => SettingsService.targetScreens.length === 0 || SettingsService.targetScreens.includes(screen.name))

    function resolveOutput(preferred: string): string {
        if (screens.some(screen => screen.name === preferred))
            return preferred;
        const focused = NiriService.focusedOutput;
        if (screens.some(screen => screen.name === focused))
            return focused;
        return barScreens[0]?.name ?? screens[0]?.name ?? "";
    }

    function open(kind: string, preferred: string, page: string, section: string): void {
        const selected = resolveOutput(preferred);
        if (kind === "power-menu" && (!preferred || preferred !== selected))
            return;
        route = { kind, output: selected, page, section };
    }

    function close(kind: string): void {
        if (kind === "" || active === kind)
            route = { kind: "", output: "", page: "", section: "" };
    }

    function shown(kind: string, screen: string): bool {
        return active === kind && output !== "" && output === screen;
    }

    onScreensChanged: {
        if (!active || screens.some(screen => screen.name === output))
            return;
        if (active === "power-menu")
            close(active);
        else
            open(active, "", route.page, route.section);
    }
}

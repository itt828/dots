pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.core.services
import qs.core.settings

QtObject {
    id: root

    readonly property OverlayHandle controlCenter: Handle { key: "control-center" }
    readonly property OverlayHandle notifications: Handle { key: "notifications" }
    readonly property OverlayHandle powerMenu: Handle { key: "power-menu"; requiresExplicitOutput: true }
    readonly property OverlayHandle launcher: Handle { key: "launcher" }
    readonly property OverlayHandle clipboard: Handle { key: "clipboard" }

    readonly property string active: _route.handle?.key ?? ""
    readonly property string output: _route.output
    readonly property var screens: Quickshell.screens
    readonly property var barScreens: screens.filter(screen => SettingsService.targetScreens.length === 0 || SettingsService.targetScreens.includes(screen.name))
    property var _route: ({ handle: null, output: "" })

    component Handle: OverlayHandle {
        router: root
    }

    function resolveOutput(preferred: string): string {
        if (screens.some(screen => screen.name === preferred))
            return preferred;
        const focused = NiriService.focusedOutput;
        if (screens.some(screen => screen.name === focused))
            return focused;
        return barScreens[0]?.name ?? screens[0]?.name ?? "";
    }

    function open(handle: OverlayHandle, preferred: string, options: var): void {
        const selected = resolveOutput(preferred);
        if (handle.requiresExplicitOutput && (!preferred || preferred !== selected))
            return;
        handle._options = options ?? {};
        _route = { handle, output: selected };
    }

    function close(): void {
        _route = { handle: null, output: "" };
    }

    function suspend(): var {
        const handle = _route.handle;
        const previous = handle ? { handle, output, options: handle.options } : null;
        close();
        return previous;
    }

    function restore(previous: var): void {
        if (previous && !active)
            open(previous.handle, previous.output, previous.options);
    }

    onScreensChanged: {
        const handle = _route.handle;
        if (!handle || screens.some(screen => screen.name === output))
            return;
        if (handle.requiresExplicitOutput)
            close();
        else
            _route = { handle, output: resolveOutput("") };
    }
}

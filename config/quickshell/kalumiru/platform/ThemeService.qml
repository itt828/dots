pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

QtObject {
    readonly property bool loaded: SettingsService.loaded
    readonly property var availableModes: ["light", "dark", "schedule"]
    readonly property var availablePalettes: (SettingsService.snapshot?.theme?.available ?? ["kalumiru"]).map(name => ({
                name,
                label: name.split(/[-_]/).map(part => part ? part[0].toUpperCase() + part.slice(1) : "").join(" ")
            }))
    readonly property string configuredMode: SettingsService.get("appearance.mode") ?? "light"
    readonly property string currentPalette: SettingsService.snapshot?.theme?.name ?? "kalumiru"
    readonly property SystemClock clock: SystemClock {
        precision: SystemClock.Minutes
    }
    readonly property string currentMode: displayMode(configuredMode, clock.date.getHours())
    readonly property var paletteData: SettingsService.snapshot?.theme?.colors ?? ({ light: {}, dark: {} })
    readonly property var current: paletteData[currentMode]

    function displayMode(mode: string, hour: int): string {
        if (mode === "schedule" || mode === "auto")
            return hour >= 18 || hour < 6 ? "dark" : "light";
        return mode === "dark" ? "dark" : "light";
    }
    function setPalette(palette: string): bool {
        const name = palette.trim().toLowerCase();
        return availablePalettes.some(entry => entry.name === name) && SettingsService.set("appearance.palette", name);
    }
    function setMode(mode: string): bool {
        const name = mode.trim().toLowerCase();
        const normalized = name === "auto" ? "schedule" : name;
        return availableModes.includes(normalized) && SettingsService.set("appearance.mode", normalized);
    }
    function toggleTheme(): string {
        const mode = currentMode === "dark" ? "light" : "dark";
        return setMode(mode) ? mode : currentMode;
    }
}

import Quickshell
import Quickshell.Io
import qs.core.settings

Scope {
    IpcHandler {
        target: "theme"

        function current(): string {
            return ThemeService.currentPalette + " " + ThemeService.currentMode;
        }

        function list(): string {
            return ThemeService.availablePalettes.map(entry => entry.name).join("\n");
        }

        function set(name: string): string {
            return ThemeService.setPalette(name) ? name.trim().toLowerCase() : "unknown palette: " + name;
        }

        function setPalette(name: string): string {
            return ThemeService.setPalette(name) ? name.trim().toLowerCase() : "unknown palette: " + name;
        }

        function setMode(mode: string): string {
            return ThemeService.setMode(mode) ? ThemeService.displayMode(mode.trim().toLowerCase(), ThemeService.clock.date.getHours()) : "unknown mode: " + mode;
        }

        function toggle(): string {
            return ThemeService.toggleTheme();
        }
    }
}

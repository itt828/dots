pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    readonly property var availablePalettes: detectedPalettes.map(name => ({
                "name": name,
                "label": paletteLabel(name)
            }))
    readonly property var availableModes: ["light", "dark", "auto"]

    readonly property var fallbackPalette: parsePalette(defaultPaletteFile.text())
    property var paletteOverrides: null
    readonly property var paletteData: ({
            light: Object.assign({}, fallbackPalette.light, paletteOverrides?.light),
            dark: Object.assign({}, fallbackPalette.dark, paletteOverrides?.dark)
        })

    property string configuredPalette: "kalumiru"
    property string configuredMode: "light"
    property var detectedPalettes: ["kalumiru"]
    property bool loaded: false
    property bool paletteLoadFinished: false
    property bool modeLoadFinished: false
    property bool paletteTouched: false
    property bool modeTouched: false
    property string savedPalette: ""
    property string savedMode: ""

    readonly property string currentPalette: hasPalette(configuredPalette) ? configuredPalette : (detectedPalettes.length > 0 ? detectedPalettes[0] : "kalumiru")
    readonly property SystemClock clock: SystemClock {
        precision: SystemClock.Minutes
    }
    readonly property string currentMode: configuredMode === "auto" ? (clock.date.getHours() >= 18 || clock.date.getHours() < 6 ? "dark" : "light") : configuredMode === "dark" ? "dark" : "light"
    readonly property string currentName: currentPalette + "-" + currentMode
    readonly property var current: paletteData[currentMode]

    readonly property FolderListModel paletteDirectory: FolderListModel {
        folder: Qt.resolvedUrl("../config/palettes")
        nameFilters: ["*.toml"]
        showDirs: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name

        onCountChanged: root.refreshPalettes()
        onStatusChanged: {
            if (status === FolderListModel.Ready)
                root.refreshPalettes();
        }
    }

    readonly property FileView defaultPaletteFile: FileView {
        path: Quickshell.shellPath("config/palettes/kalumiru.toml")
        blockLoading: true
    }

    readonly property FileView paletteFile: FileView {
        path: Quickshell.shellPath("config/palettes/" + root.currentPalette + ".toml")
        blockLoading: true
        watchChanges: true

        onLoaded: root.loadPalette(text())
        onFileChanged: paletteReloadTimer.restart()
        onLoadFailed: error => console.warn("Failed to load palette:", path, error)
    }

    readonly property Timer paletteReloadTimer: Timer {
        interval: 50
        onTriggered: root.paletteFile.reload()
    }

    Component.onCompleted: {
        finishLoad();
        paletteFile.reload();
    }

    onCurrentPaletteChanged: {
        paletteOverrides = null;
        paletteFile.reload();
    }

    function hasPalette(name: string): bool {
        return detectedPalettes.includes(name);
    }

    function paletteLabel(name: string): string {
        return name.split(/[-_]/).map(part => part.length === 0 ? "" : part[0].toUpperCase() + part.slice(1)).join(" ");
    }

    function refreshPalettes(): void {
        const names = [];
        for (let index = 0; index < paletteDirectory.count; index++) {
            const fileName = paletteDirectory.get(index, "fileName");
            const name = fileName.endsWith(".toml") ? fileName.slice(0, -5).toLowerCase() : "";
            if (/^[a-z0-9][a-z0-9_-]*$/.test(name) && !names.includes(name))
                names.push(name);
        }
        detectedPalettes = names.length > 0 ? names : ["kalumiru"];
    }

    function tomlValue(value: string): string {
        const commentless = stripTomlComment(value).trim();
        if (commentless.length >= 2) {
            const first = commentless[0];
            const last = commentless[commentless.length - 1];
            if ((first === "\"" && last === "\"") || (first === "'" && last === "'"))
                return commentless.slice(1, -1);
        }
        return commentless;
    }

    function stripTomlComment(line: string): string {
        let quote = "";
        for (let index = 0; index < line.length; index++) {
            const character = line[index];
            if ((character === "\"" || character === "'") && (index === 0 || line[index - 1] !== "\\"))
                quote = quote === "" ? character : (quote === character ? "" : quote);
            else if (character === "#" && quote === "")
                return line.slice(0, index);
        }
        return line;
    }

    function legacySelection(content: string): var {
        let section = "";
        let palette = "kalumiru";
        let mode = "light";
        for (const rawLine of content.split(/\r?\n/)) {
            const line = stripTomlComment(rawLine).trim();
            const sectionMatch = line.match(/^\[([^\]]+)\]$/);
            if (sectionMatch) {
                section = sectionMatch[1].trim();
                continue;
            }
            if (section !== "theme" || line === "")
                continue;
            const assignment = line.match(/^([A-Za-z0-9_-]+)\s*=\s*(.+)$/);
            if (!assignment)
                continue;
            if (assignment[1] === "palette")
                palette = tomlValue(assignment[2]);
            else if (assignment[1] === "mode")
                mode = tomlValue(assignment[2]);
        }
        return {
            palette: palette.trim().toLowerCase(),
            mode: mode.trim().toLowerCase()
        };
    }

    function parsePalette(content: string): var {
        const colors = { light: {}, dark: {} };
        let mode = "";
        let group = "";
        for (const [index, rawLine] of content.split(/\r?\n/).entries()) {
            const line = stripTomlComment(rawLine).trim();
            if (line === "")
                continue;
            const table = line.match(/^\[(light|dark)((?:\.[a-z][a-z0-9_]*)+)\]$/);
            if (table) {
                mode = table[1];
                group = table[2].slice(1);
                continue;
            }

            const assignment = line.match(/^([a-z][a-z0-9_]*)\s*=\s*(["'])(#[0-9A-Fa-f]{6}|#[0-9A-Fa-f]{8})\2$/);
            if (!mode || !assignment)
                throw new Error("Invalid palette entry on line " + (index + 1));
            const key = group + "." + assignment[1];
            if (Object.prototype.hasOwnProperty.call(colors[mode], key))
                throw new Error("Duplicate palette token: " + mode + "." + key);
            colors[mode][key] = assignment[3];
        }
        return colors;
    }

    function loadPalette(content: string): void {
        try {
            const colors = parsePalette(content);
            for (const mode of ["light", "dark"]) {
                for (const key of Object.keys(colors[mode])) {
                    if (!Object.prototype.hasOwnProperty.call(fallbackPalette[mode], key))
                        throw new Error("Unknown palette token: " + mode + "." + key);
                }
            }
            paletteOverrides = colors;
        } catch (error) {
            console.warn("Failed to load palette:", paletteFile.path, error.message);
        }
    }

    function finishLoad(): void {
        if (loaded || !paletteLoadFinished || !modeLoadFinished || !LegacyConfig.ready)
            return;
        const legacy = legacySelection(LegacyConfig.content);
        const palette = savedPalette !== "" ? savedPalette : legacy.palette;
        const mode = savedMode !== "" ? savedMode : legacy.mode;
        if (!paletteTouched)
            configuredPalette = /^[a-z0-9][a-z0-9_-]*$/.test(palette) ? palette : "kalumiru";
        if (!modeTouched)
            configuredMode = availableModes.includes(mode) ? mode : "light";
        loaded = true;
    }

    readonly property Connections legacyConnection: Connections {
        target: LegacyConfig
        function onReadyChanged(): void {
            root.finishLoad();
        }
    }

    readonly property BackendProcess paletteLoader: BackendProcess {
        running: true
        arguments: ["state", "load", "theme"]
        stdout: StdioCollector {
            onStreamFinished: root.savedPalette = text.trim()
        }
        onExited: {
            root.paletteLoadFinished = true;
            root.finishLoad();
        }
    }

    readonly property BackendProcess modeLoader: BackendProcess {
        running: true
        arguments: ["state", "load", "mode"]
        stdout: StdioCollector {
            onStreamFinished: root.savedMode = text.trim()
        }
        onExited: {
            root.modeLoadFinished = true;
            root.finishLoad();
        }
    }

    readonly property BackendProcess paletteSaver: BackendProcess {
        property string pending: ""
        function save(name: string): void {
            if (running) {
                pending = name;
                return;
            }
            pending = "";
            execute(["state", "save", "theme", name]);
        }
        onExited: {
            if (pending !== "") {
                const next = pending;
                pending = "";
                execute(["state", "save", "theme", next]);
            }
        }
    }

    readonly property BackendProcess modeSaver: BackendProcess {
        property string pending: ""
        function save(name: string): void {
            if (running) {
                pending = name;
                return;
            }
            pending = "";
            execute(["state", "save", "mode", name]);
        }
        onExited: {
            if (pending !== "") {
                const next = pending;
                pending = "";
                execute(["state", "save", "mode", next]);
            }
        }
    }

    function setPalette(name: string): bool {
        const normalizedName = name.trim().toLowerCase();
        if (!hasPalette(normalizedName))
            return false;
        paletteTouched = true;
        configuredPalette = normalizedName;
        paletteSaver.save(normalizedName);
        return true;
    }

    function setMode(mode: string): bool {
        const normalizedMode = mode.trim().toLowerCase();
        if (!availableModes.includes(normalizedMode))
            return false;
        modeTouched = true;
        configuredMode = normalizedMode;
        modeSaver.save(normalizedMode);
        return true;
    }

    function setTheme(name: string): bool {
        return setPalette(name);
    }

    function toggleTheme(): string {
        const nextMode = currentMode === "dark" ? "light" : "dark";
        setMode(nextMode);
        return nextMode;
    }
}

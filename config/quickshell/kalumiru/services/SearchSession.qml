pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property bool visible: false
    property string focusedOutputName: ""
    readonly property var screens: Quickshell.screens
    property bool _opening: false
    property string query: ""
    required property string defaultCategory
    property var scopes: []
    property var shortcuts: ({})

    signal opening
    signal activated(var item)
    signal submittedWithoutResult

    readonly property var parsed: parse(query)
    readonly property string category: parsed.category
    readonly property bool choosingScope: scopes.length > 0 && query.trim() === "/"
    readonly property var results: choosingScope ? scopes.slice(1).map(scope => ({
                kind: "scope",
                value: scope.key,
                title: scope.label,
                subtitle: scope.prefix
            })) : _results
    readonly property bool searching: visible && !choosingScope && (refreshTimer.running || _queryProcess.running)
    property var _results: []
    property int selectedIndex: 0
    property int _queryRevision: 0
    property int _activeRevision: -1
    property string _response: ""

    function parse(value: string): var {
        const input = value.replace(/^\s+/, "");
        const match = /^\/[^\s/]+(?=\s|$)/.exec(input);
        const scope = match && scopes.find(item => item.prefix === match[0].toLowerCase());
        return scope ? {
            category: scope.key,
            text: input.slice(match[0].length).trim()
        } : {
            category: defaultCategory,
            text: input.trim()
        };
    }

    onQueryChanged: {
        _results = [];
        selectedIndex = 0;
        refresh();
    }

    onScreensChanged: if (visible)
        focusedOutputName = availableOutputName(focusedOutputName)

    function refresh(): void {
        _queryRevision++;
        if (visible && !choosingScope)
            refreshTimer.restart();
        else
            refreshTimer.stop();
    }

    function openOnOutput(outputName: string, scope: string): void {
        close();
        if (scope !== "")
            setCategory(scope);
        requestOpen(outputName);
    }

    function availableOutputName(outputName: string): string {
        if (screens.some(screen => screen.name === outputName))
            return outputName;
        return screens[0]?.name ?? "";
    }

    function showOnOutput(outputName: string): void {
        ControlCenterService.visible = false;
        PowerService.visible = false;
        NotificationService.panelVisible = false;
        focusedOutputName = availableOutputName(outputName);
        visible = true;
        refresh();
    }

    function open(): void {
        requestOpen("");
    }

    function requestOpen(outputName: string): void {
        opening();
        visible = false;
        if (outputName || screens.length === 1) {
            _opening = false;
            showOnOutput(outputName || screens[0].name);
            return;
        }

        _opening = true;
        focusedOutputName = "";
        if (!_focusedOutputProcess.running)
            _focusedOutputProcess.running = true;
    }

    function close(): void {
        _opening = false;
        visible = false;
        query = "";
        _results = [];
        selectedIndex = 0;
        refreshTimer.stop();
    }

    function toggle(): void {
        if (visible || _opening)
            close();
        else
            open();
    }

    function setCategory(value: string): void {
        const scope = scopes.find(item => item.key === value);
        if (!scope)
            return;
        const terms = choosingScope ? "" : parsed.text;
        query = scope.prefix ? scope.prefix + " " + terms : terms;
        selectedIndex = 0;
    }

    function submit(): void {
        if (results.length > 0)
            activate(results[Math.min(selectedIndex, results.length - 1)]);
        else
            submittedWithoutResult();
    }

    function moveSelection(offset: int): void {
        const count = results.length;
        if (count > 0)
            selectedIndex = (selectedIndex + count + offset) % count;
    }

    function activate(item: var): void {
        if (item)
            activated(item);
    }

    readonly property BackendProcess _focusedOutputProcess: BackendProcess {
        arguments: ["niri", "focused-output"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const output = JSON.parse(text);
                    if (root._opening)
                        root.focusedOutputName = output?.name || "";
                } catch (e) {
                    if (root._opening)
                        root.focusedOutputName = "";
                }
            }
        }
        onExited: {
            if (!root._opening)
                return;
            root._opening = false;
            root.showOnOutput(root.focusedOutputName);
        }
    }

    readonly property Timer refreshTimer: Timer {
        interval: 100
        onTriggered: {
            if (root._queryProcess.running)
                return;
            root._activeRevision = root._queryRevision;
            root._response = "";
            root._queryProcess.execute(["search", "query", root.parsed.text, root.category]);
        }
    }

    readonly property BackendProcess _queryProcess: BackendProcess {
        stdout: StdioCollector {
            onStreamFinished: root._response = text
        }
        onExited: {
            if (!root.visible || root.choosingScope)
                return;
            if (root._activeRevision !== root._queryRevision) {
                root.refresh();
                return;
            }
            try {
                root._results = JSON.parse(root._response);
                root.selectedIndex = 0;
            } catch (e) {
                root._results = [];
                console.warn("Search query failed:", e);
            }
        }
    }
}

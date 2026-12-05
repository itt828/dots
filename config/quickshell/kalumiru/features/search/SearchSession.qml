pragma ComponentBehavior: Bound
import QtQuick
import qs.app
import qs.platform

QtObject {
    id: root

    required property string overlay
    readonly property bool visible: OverlayRouter.active === overlay
    readonly property string focusedOutputName: visible ? OverlayRouter.output : ""
    property bool _queryPending: false
    property string query: ""
    required property string defaultCategory
    property var scopes: []
    property var shortcuts: ({})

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
    readonly property bool searching: visible && !choosingScope && (refreshTimer.running || _queryPending)
    property var _results: []
    property int selectedIndex: 0
    property int _queryRevision: 0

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

    onVisibleChanged: {
        if (visible) {
            refresh();
        } else {
            query = "";
            _results = [];
            selectedIndex = 0;
            refresh();
        }
    }

    function refresh(): void {
        _queryRevision++;
        _queryPending = false;
        if (visible && !choosingScope)
            refreshTimer.restart();
        else
            refreshTimer.stop();
    }

    function openOnOutput(outputName: string, scope: string): void {
        query = "";
        if (scope)
            setCategory(scope);
        OverlayRouter.open(overlay, outputName, "", "");
        refresh();
    }

    function open(): void {
        openOnOutput("", "");
    }

    function close(): void {
        OverlayRouter.close(overlay);
    }

    function toggle(): void {
        if (visible)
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

    readonly property Connections backendConnection: Connections {
        target: BackendClient
        function onReadyChanged(): void {
            if (BackendClient.ready && root.visible)
                root.refresh();
        }
        function onEventReceived(name: string, value: var): void {
            if (root.visible && root.overlay === "launcher" && (name === "applications" || name === "config"))
                root.refresh();
        }
    }

    readonly property Timer refreshTimer: Timer {
        interval: 100
        onTriggered: {
            const revision = root._queryRevision;
            root._queryPending = true;
            const method = root.overlay === "clipboard" ? "clipboard.query" : "launcher.query";
            BackendClient.request(method, { query: root.parsed.text, scope: root.category }, (value, error) => {
                if (revision !== root._queryRevision || !root.visible || root.choosingScope)
                    return;
                root._queryPending = false;
                root._results = Array.isArray(value) ? value : [];
                root.selectedIndex = 0;
                if (error && BackendClient.ready)
                    console.warn("Search query failed:", error);
            });
        }
    }
}

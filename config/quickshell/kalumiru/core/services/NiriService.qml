pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.core.backend

QtObject {
    id: root

    readonly property var snapshot: BackendClient.desktopSnapshot
    readonly property var workspaces: snapshot?.workspaces ?? []
    readonly property string focusedOutput: snapshot?.focused_output ?? ""
    readonly property string focusedWindowTitle: snapshot?.focused_title ?? ""

    function activateWorkspace(output: string, index: int): void {
        if (!output || index < 1)
            return;
        const args = ["niri", "focus", output, String(index)];
        if (focusCommand.running)
            focusCommand.pending = args;
        else
            focusCommand.execute(args);
    }

    readonly property BackendProcess focusCommand: BackendProcess {
        property var pending: null
        onExited: {
            if (!pending)
                return;
            const next = pending;
            pending = null;
            execute(next);
        }
    }
}

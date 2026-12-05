pragma ComponentBehavior: Bound
import QtQuick

QtObject {
    id: root

    required property QtObject router
    required property string key
    property bool requiresExplicitOutput: false

    readonly property bool visible: router.active === key
    readonly property string output: visible ? router.output : ""
    // Keep the last arguments available while the popup animates out.
    readonly property var options: _options
    property var _options: ({})

    function shown(screen: string): bool {
        return output !== "" && output === screen;
    }

    function open(preferred, options): void {
        router.open(root, preferred ?? "", options);
    }

    function close(): void {
        if (visible)
            router.close();
    }

    function toggle(preferred, options): void {
        if (visible && (!preferred || output === preferred))
            close();
        else
            open(preferred, options);
    }
}

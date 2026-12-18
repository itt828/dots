pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import qs.design.components as Ui

Scope {
    id: root

    required property SearchSession session
    required property string windowNamespace
    required property string placeholder
    required property string emptyText
    property string footerActionText: ""

    signal footerActionTriggered

    Variants {
        model: Quickshell.screens

        Ui.OverlayWindow {
            id: searchWindow

            required property ShellScreen modelData

            screen: modelData
            WlrLayershell.namespace: root.windowNamespace
            WlrLayershell.keyboardFocus: popupActive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            onDismissed: root.session.closeRequested()

            popupActive: root.session.visible && modelData.name === root.session.focusedOutputName
            popupSurface: panel

            SearchPanel {
                id: panel

                shown: searchWindow.popupActive
                screenWidth: searchWindow.modelData.width
                screenHeight: searchWindow.modelData.height
                session: root.session
                placeholder: root.placeholder
                emptyText: root.emptyText
                footerActionText: root.footerActionText
                onFooterActionTriggered: root.footerActionTriggered()
            }
        }
    }
}

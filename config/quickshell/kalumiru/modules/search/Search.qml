pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.ui.widgets

Scope {
    Variants {
        model: Quickshell.screens

        QsPopupWindow {
            id: searchWindow

            required property ShellScreen modelData

            screen: modelData
            WlrLayershell.namespace: "kalumiru:search"
            WlrLayershell.keyboardFocus: popupActive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            onDismissed: SearchService.close()

            popupActive: SearchService.visible && modelData.name === SearchService.focusedOutputName
            popupSurface: panel

            SearchPanel {
                id: panel

                shown: searchWindow.popupActive
                screenWidth: searchWindow.modelData.width
                screenHeight: searchWindow.modelData.height
            }
        }
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.bar
import qs.services
import qs.ui.widgets

Scope {
    id: root

    required property Bar bar

    Variants {
        model: Quickshell.screens

        QsPopupWindow {
            id: searchWindow

            required property ShellScreen modelData

            screen: modelData
            popupActive: SearchService.visible
            popupSurface: panel
            passthroughRegion: root.bar.popupTriggerRegion(searchWindow.screen)
            WlrLayershell.namespace: "kalumiru:search"
            // Niri grants layer-shell keyboard focus on its active output.
            WlrLayershell.keyboardFocus: popupActive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            onDismissed: SearchService.close()

            Item {
                id: hiddenInputHost

                // Keep the search input focusable on outputs without the visible panel.
                clip: true
            }

            SearchPanel {
                id: panel

                shown: searchWindow.popupActive && searchWindow.modelData.name === SearchService.focusedOutputName
                screenWidth: searchWindow.modelData.width
                screenHeight: searchWindow.modelData.height
                keyboardInputHost: hiddenInputHost
            }
        }
    }
}

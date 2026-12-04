pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import qs.ui.theme

PanelWindow {
    id: root

    required property QsPopupSurface popupSurface
    required property bool popupActive
    property Region passthroughRegion: null

    signal dismissed()

    visible: popupActive || popupSurface.reveal > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    BackgroundEffect.blurRegion: Region {
        item: root.popupSurface.blurActive ? root.popupSurface : null
        radius: Theme.radiusLarge
    }
    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    mask: dismissArea.inputRegion

    QsPopupDismissArea {
        id: dismissArea

        enabled: root.popupActive
        passthroughRegion: root.passthroughRegion
        onClicked: root.dismissed()
    }

    QsWindowShadow {
        surface: root.popupSurface
    }
}

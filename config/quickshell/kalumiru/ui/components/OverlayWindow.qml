pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    required property PopupSurface popupSurface
    required property bool popupActive
    property Region passthroughRegion: null
    property bool blurEnabled: true

    signal dismissed

    visible: popupActive || popupSurface.reveal > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    BackgroundEffect.blurRegion: Region {
        item: root.blurEnabled && root.popupSurface.blurActive ? root.popupSurface : null
        radius: root.popupSurface.radius
    }
    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    mask: dismissArea.inputRegion

    PopupDismissArea {
        id: dismissArea

        enabled: root.popupActive
        passthroughRegion: root.passthroughRegion
        onClicked: root.dismissed()
    }

    WindowShadow {
        surface: root.popupSurface
    }
}

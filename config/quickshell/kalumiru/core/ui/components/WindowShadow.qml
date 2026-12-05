import QtQuick
import QtQuick.Effects
import qs.core.ui.foundations

RectangularShadow {
    id: root

    required property Rectangle surface
    property Tokens.ShadowStyle preset: Tokens.shadow.window
    readonly property PopupSurface popup: surface as PopupSurface

    anchors.fill: surface
    radius: surface.radius
    visible: surface.visible
    opacity: surface.opacity
    scale: surface.scale
    transformOrigin: surface.transformOrigin
    transform: Translate {
        x: root.popup?.offsetX ?? 0
        y: root.popup?.offsetY ?? 0
    }
    z: surface.z
    color: preset.color
    blur: preset.blur
    offset: preset.offset
}

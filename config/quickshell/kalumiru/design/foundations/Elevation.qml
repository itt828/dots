pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick

QtObject {
    readonly property ShadowStyle window: ShadowStyle {
        blur: 18
        offsetY: 12
    }
    readonly property ShadowStyle toast: ShadowStyle {
        blur: 16
        offsetY: 8
    }
    readonly property ShadowStyle bar: ShadowStyle {
        blur: 9
        offsetY: 3
    }

    component ShadowStyle: QtObject {
        required property int blur
        required property int offsetY

        readonly property color color: Colors.effect.shadow
        readonly property vector2d offset: Qt.vector2d(0, offsetY)
        readonly property int padding: blur + Math.abs(offsetY)
    }
}

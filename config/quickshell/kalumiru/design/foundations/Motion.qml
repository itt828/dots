pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick

QtObject {
    property real scale: 1
    readonly property bool enabled: scale > 0
    readonly property int fast: Math.round(120 * scale)
    readonly property int normal: Math.round(205 * scale)
    readonly property int enter: Math.round(275 * scale)
    readonly property int exit: Math.round(175 * scale)
    readonly property int toastSlide: 28
}

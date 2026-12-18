pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick

QtObject {
    id: root

    readonly property SpaceScale space: SpaceScale {}
    readonly property CornerScale corner: CornerScale {}
    readonly property StrokeScale stroke: StrokeScale {}
    readonly property IconScale icon: IconScale {}
    readonly property LayoutMetrics layout: LayoutMetrics {}
    readonly property SurfaceMaterial material: SurfaceMaterial {}

    component SpaceScale: QtObject {
        readonly property int xxs: 2
        readonly property int xs: 4
        readonly property int sm: 6
        readonly property int md: 8
        readonly property int base: 10
        readonly property int lg: 12
        readonly property int xl: 16
        readonly property int xxl: 24
        readonly property int xxxl: 32
    }

    component CornerScale: QtObject {
        readonly property int xs: 2
        readonly property int sm: 6
        readonly property int md: 8
        readonly property int lg: 12
        readonly property int xl: 16
        readonly property int xxl: 20
    }

    component StrokeScale: QtObject {
        readonly property int border: 1
        readonly property int focus: 2
        readonly property int focusGap: 1
        readonly property int focusOutset: focus + focusGap
        readonly property int selection: 2
        readonly property int selectionEmphasis: 3
    }

    component IconScale: QtObject {
        readonly property int xxs: 12
        readonly property int xs: 14
        readonly property int sm: 16
        readonly property int md: 20
        readonly property int lg: 24
        readonly property int xl: 28
    }

    component LayoutMetrics: QtObject {
        readonly property int barHeight: 46
        readonly property int barInset: root.space.md
        readonly property int barContentHeight: barHeight - barInset
        readonly property int panelTop: barHeight + root.space.xl
        readonly property int panelInset: root.space.xxl
        readonly property int panelWidth: 494
        readonly property int barWideBreakpoint: 1280
    }

    component SurfaceMaterial: QtObject {
        readonly property real floatingOpacity: 0.94
        readonly property real floatingBorderOpacity: 0.85
    }
}

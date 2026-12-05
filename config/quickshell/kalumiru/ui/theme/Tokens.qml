pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.services

QtObject {
    id: root

    readonly property SpaceScale space: SpaceScale {}
    readonly property CornerScale corner: CornerScale {}
    readonly property StrokeScale stroke: StrokeScale {}
    readonly property Typography font: Typography {}
    readonly property IconScale icon: IconScale {}
    readonly property ShadowStyles shadow: ShadowStyles {}
    readonly property LayoutMetrics layout: LayoutMetrics {}
    readonly property SurfaceMaterial material: SurfaceMaterial {}
    readonly property MotionTimings motion: MotionTimings {}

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

    component Typography: QtObject {
        readonly property FontFamilies family: FontFamilies {}
        readonly property FontSizes size: FontSizes {}
        readonly property FontWeights weight: FontWeights {}
        readonly property font body: Qt.font({ family: family.ui, pixelSize: size.body, weight: weight.regular })
        readonly property font bodyBold: Qt.font({ family: family.ui, pixelSize: size.body, weight: weight.bold })
    }

    component FontFamilies: QtObject {
        readonly property string ui: {
            const families = Qt.fontFamilies();
            return families.includes("M PLUS 1") ? "M PLUS 1" : families.includes("M+ 1p") ? "M+ 1p" : "sans-serif";
        }
        readonly property string mono: "monospace"
        readonly property string icon: iconFont.name
        readonly property FontLoader iconFont: FontLoader {
            source: "../../assets/fonts/Phosphor.ttf"
        }
    }

    component FontSizes: QtObject {
        readonly property int caption: 10
        readonly property int label: 12
        readonly property int body: 14
        readonly property int subtitle: 16
        readonly property int heading: 18
        readonly property int title: 22
        readonly property int display: 24
        readonly property int clock: 96
    }

    component FontWeights: QtObject {
        readonly property int regular: Font.Normal
        readonly property int medium: Font.Medium
        readonly property int semibold: Font.DemiBold
        readonly property int bold: Font.Bold
    }

    component IconScale: QtObject {
        readonly property int xxs: 12
        readonly property int xs: 14
        readonly property int sm: 16
        readonly property int md: 20
        readonly property int lg: 24
        readonly property int xl: 28
    }

    component ShadowStyle: QtObject {
        required property int blur
        required property int offsetY

        readonly property color color: Colors.effect.shadow
        readonly property vector2d offset: Qt.vector2d(0, offsetY)
        readonly property int padding: blur + Math.abs(offsetY)
    }

    component ShadowStyles: QtObject {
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

    component MotionTimings: QtObject {
        readonly property real scale: Math.max(0, SettingsService.animationDuration) / 200
        readonly property bool enabled: scale > 0
        readonly property int fast: Math.round(120 * scale)
        readonly property int normal: Math.round(205 * scale)
        readonly property int enter: Math.round(275 * scale)
        readonly property int exit: Math.round(175 * scale)
        readonly property int toastSlide: 28
    }
}

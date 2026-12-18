pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick

QtObject {
    readonly property FontFamilies family: FontFamilies {}
    readonly property FontSizes size: FontSizes {}
    readonly property FontWeights weight: FontWeights {}
    readonly property font body: Qt.font({ family: family.ui, pixelSize: size.body, weight: weight.regular })
    readonly property font bodyBold: Qt.font({ family: family.ui, pixelSize: size.body, weight: weight.bold })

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
}

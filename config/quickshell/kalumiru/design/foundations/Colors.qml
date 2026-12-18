pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick

QtObject {
    id: root

    property var palette: ({})

    readonly property SurfaceColors surface: SurfaceColors {}
    readonly property ContentColors content: ContentColors {}
    readonly property BorderColors border: BorderColors {}
    readonly property FocusColors focus: FocusColors {}
    readonly property InteractionColors interaction: InteractionColors {}
    readonly property ProgressColors progress: ProgressColors {}
    readonly property ToggleColors toggle: ToggleColors {}
    readonly property EffectColors effect: EffectColors {}
    readonly property ActionVariants action: ActionVariants {}
    readonly property SelectionColors selection: SelectionColors {}
    readonly property StatusColors status: StatusColors {}

    function withAlpha(color: color, alpha: real): color {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    component SurfaceColors: QtObject {
        readonly property color panel: root.palette["surface.panel"] ?? "transparent"
        readonly property color floating: root.palette["surface.floating"] ?? "transparent"
        readonly property color inset: root.palette["surface.inset"] ?? "transparent"
        readonly property color control: root.palette["surface.control"] ?? "transparent"
        readonly property color inverse: root.palette["surface.inverse"] ?? "transparent"
    }

    component ContentColors: QtObject {
        readonly property color primary: root.palette["content.primary"] ?? "transparent"
        readonly property color secondary: root.palette["content.secondary"] ?? "transparent"
        readonly property color disabled: root.palette["content.disabled"] ?? "transparent"
        readonly property color onInverse: root.palette["content.on_inverse"] ?? "transparent"
    }

    component BorderColors: QtObject {
        readonly property color subtle: root.palette["border.subtle"] ?? "transparent"
        readonly property color control: root.palette["border.control"] ?? "transparent"
    }

    component FocusColors: QtObject {
        readonly property color ring: root.palette["focus.ring"] ?? "transparent"
        readonly property color ringOnInverse: root.palette["focus.ring_on_inverse"] ?? "transparent"
    }

    component InteractionColors: QtObject {
        readonly property color backgroundHover: root.palette["interaction.background_hover"] ?? "transparent"
        readonly property color backgroundPressed: root.palette["interaction.background_pressed"] ?? "transparent"
        readonly property color backgroundDisabled: root.palette["interaction.background_disabled"] ?? "transparent"
    }

    component ProgressColors: QtObject {
        readonly property color track: root.palette["progress.track"] ?? "transparent"
        readonly property color fill: root.palette["progress.fill"] ?? "transparent"
    }

    component ToggleColors: QtObject {
        readonly property color trackOn: root.palette["toggle.track_on"] ?? "transparent"
        readonly property color trackOff: root.palette["toggle.track_off"] ?? "transparent"
        readonly property color thumbOn: root.palette["toggle.thumb_on"] ?? "transparent"
        readonly property color thumbOff: root.palette["toggle.thumb_off"] ?? "transparent"
    }

    component EffectColors: QtObject {
        readonly property color scrim: root.palette["effect.scrim"] ?? "transparent"
        readonly property color shadow: root.palette["effect.shadow"] ?? "transparent"
    }

    component ActionVariants: QtObject {
        readonly property ActionColors primary: ActionColors { token: "action.primary" }
        readonly property ActionColors destructive: ActionColors { token: "action.destructive" }
    }

    component SelectionColors: QtObject {
        readonly property ItemSelectionColors item: ItemSelectionColors { token: "selection.item" }
        readonly property PairedColors text: PairedColors { token: "selection.text" }
    }

    component StatusColors: QtObject {
        readonly property PairedColors info: PairedColors { token: "status.info" }
        readonly property PairedColors success: PairedColors { token: "status.success" }
        readonly property PairedColors warning: PairedColors { token: "status.warning" }
        readonly property PairedColors error: PairedColors { token: "status.error" }
    }

    component PairedColors: QtObject {
        required property string token
        readonly property color background: root.palette[token + ".background"] ?? "transparent"
        readonly property color foreground: root.palette[token + ".foreground"] ?? "transparent"
    }

    component ItemSelectionColors: PairedColors {
        readonly property color indicator: root.palette[token + ".indicator"] ?? "transparent"
    }

    component ActionColors: PairedColors {
        readonly property color backgroundHover: root.palette[token + ".background_hover"] ?? "transparent"
        readonly property color backgroundPressed: root.palette[token + ".background_pressed"] ?? "transparent"
    }
}

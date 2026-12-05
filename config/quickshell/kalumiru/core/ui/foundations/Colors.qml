pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.core.services
QtObject {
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
        readonly property color panel: ThemeService.current["surface.panel"] ?? "transparent"
        readonly property color floating: ThemeService.current["surface.floating"] ?? "transparent"
        readonly property color inset: ThemeService.current["surface.inset"] ?? "transparent"
        readonly property color control: ThemeService.current["surface.control"] ?? "transparent"
        readonly property color inverse: ThemeService.current["surface.inverse"] ?? "transparent"
    }

    component ContentColors: QtObject {
        readonly property color primary: ThemeService.current["content.primary"] ?? "transparent"
        readonly property color secondary: ThemeService.current["content.secondary"] ?? "transparent"
        readonly property color disabled: ThemeService.current["content.disabled"] ?? "transparent"
        readonly property color onInverse: ThemeService.current["content.on_inverse"] ?? "transparent"
    }

    component BorderColors: QtObject {
        readonly property color subtle: ThemeService.current["border.subtle"] ?? "transparent"
        readonly property color control: ThemeService.current["border.control"] ?? "transparent"
    }

    component FocusColors: QtObject {
        readonly property color ring: ThemeService.current["focus.ring"] ?? "transparent"
        readonly property color ringOnInverse: ThemeService.current["focus.ring_on_inverse"] ?? "transparent"
    }

    component InteractionColors: QtObject {
        readonly property color backgroundHover: ThemeService.current["interaction.background_hover"] ?? "transparent"
        readonly property color backgroundPressed: ThemeService.current["interaction.background_pressed"] ?? "transparent"
        readonly property color backgroundDisabled: ThemeService.current["interaction.background_disabled"] ?? "transparent"
    }

    component ProgressColors: QtObject {
        readonly property color track: ThemeService.current["progress.track"] ?? "transparent"
        readonly property color fill: ThemeService.current["progress.fill"] ?? "transparent"
    }

    component ToggleColors: QtObject {
        readonly property color trackOn: ThemeService.current["toggle.track_on"] ?? "transparent"
        readonly property color trackOff: ThemeService.current["toggle.track_off"] ?? "transparent"
        readonly property color thumbOn: ThemeService.current["toggle.thumb_on"] ?? "transparent"
        readonly property color thumbOff: ThemeService.current["toggle.thumb_off"] ?? "transparent"
    }

    component EffectColors: QtObject {
        readonly property color scrim: ThemeService.current["effect.scrim"] ?? "transparent"
        readonly property color shadow: ThemeService.current["effect.shadow"] ?? "transparent"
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
        readonly property color background: ThemeService.current[token + ".background"] ?? "transparent"
        readonly property color foreground: ThemeService.current[token + ".foreground"] ?? "transparent"
    }

    component ItemSelectionColors: PairedColors {
        readonly property color indicator: ThemeService.current[token + ".indicator"] ?? "transparent"
    }

    component ActionColors: PairedColors {
        readonly property color backgroundHover: ThemeService.current[token + ".background_hover"] ?? "transparent"
        readonly property color backgroundPressed: ThemeService.current[token + ".background_pressed"] ?? "transparent"
    }
}

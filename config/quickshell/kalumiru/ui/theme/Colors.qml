pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import qs.services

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
        readonly property color panel: ThemeService.current["surface.panel"]
        readonly property color floating: ThemeService.current["surface.floating"]
        readonly property color inset: ThemeService.current["surface.inset"]
        readonly property color control: ThemeService.current["surface.control"]
        readonly property color inverse: ThemeService.current["surface.inverse"]
    }

    component ContentColors: QtObject {
        readonly property color primary: ThemeService.current["content.primary"]
        readonly property color secondary: ThemeService.current["content.secondary"]
        readonly property color disabled: ThemeService.current["content.disabled"]
        readonly property color onInverse: ThemeService.current["content.on_inverse"]
    }

    component BorderColors: QtObject {
        readonly property color subtle: ThemeService.current["border.subtle"]
        readonly property color control: ThemeService.current["border.control"]
    }

    component FocusColors: QtObject {
        readonly property color ring: ThemeService.current["focus.ring"]
        readonly property color ringOnInverse: ThemeService.current["focus.ring_on_inverse"]
    }

    component InteractionColors: QtObject {
        readonly property color backgroundHover: ThemeService.current["interaction.background_hover"]
        readonly property color backgroundPressed: ThemeService.current["interaction.background_pressed"]
        readonly property color backgroundDisabled: ThemeService.current["interaction.background_disabled"]
    }

    component ProgressColors: QtObject {
        readonly property color track: ThemeService.current["progress.track"]
        readonly property color fill: ThemeService.current["progress.fill"]
    }

    component ToggleColors: QtObject {
        readonly property color trackOn: ThemeService.current["toggle.track_on"]
        readonly property color trackOff: ThemeService.current["toggle.track_off"]
        readonly property color thumbOn: ThemeService.current["toggle.thumb_on"]
        readonly property color thumbOff: ThemeService.current["toggle.thumb_off"]
    }

    component EffectColors: QtObject {
        readonly property color scrim: ThemeService.current["effect.scrim"]
        readonly property color shadow: ThemeService.current["effect.shadow"]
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
        readonly property color background: ThemeService.current[token + ".background"]
        readonly property color foreground: ThemeService.current[token + ".foreground"]
    }

    component ItemSelectionColors: PairedColors {
        readonly property color indicator: ThemeService.current[token + ".indicator"]
    }

    component ActionColors: PairedColors {
        readonly property color backgroundHover: ThemeService.current[token + ".background_hover"]
        readonly property color backgroundPressed: ThemeService.current[token + ".background_pressed"]
    }
}

import QtQuick
import Quickshell
import qs.core.settings
import qs.design.foundations

Scope {
    Binding {
        target: Colors
        property: "palette"
        value: ThemeService.current ?? ({})
    }

    Binding {
        target: Motion
        property: "scale"
        value: SettingsService.motionScale
    }
}

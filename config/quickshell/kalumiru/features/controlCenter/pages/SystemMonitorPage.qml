import QtQuick
import QtQuick.Layouts
import qs.design.components as Ui
import qs.design.foundations
import qs.features.controlCenter.services

ColumnLayout {
    spacing: Tokens.space.md

    Ui.SectionLabel {
        text: "システムモニター"
    }

    Ui.PanelCard {
        Ui.DetailRow {
            title: "CPU"
            icon: Icons.cpu
            subtitle: CpuService.label
        }
        Ui.ProgressBar {
            Layout.fillWidth: true
            value: CpuService.usage
        }
    }

    Ui.PanelCard {
        Ui.DetailRow {
            title: "メモリー"
            icon: Icons.ram
            subtitle: MemoryService.label
        }
        Ui.ProgressBar {
            Layout.fillWidth: true
            value: MemoryService.usage
        }
    }
}

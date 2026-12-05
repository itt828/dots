import qs.ui.foundations
import qs.ui.components as Ui

Ui.Button {
    required property var searchService
    required property string outputName

    icon: Icons.search
    variant: Ui.Button.Ghost
    toolTip: "検索 · Super+D"
    onClicked: {
        if (searchService.visible && searchService.focusedOutputName === outputName)
            searchService.close();
        else
            searchService.openOnOutput(outputName, "all");
    }
}

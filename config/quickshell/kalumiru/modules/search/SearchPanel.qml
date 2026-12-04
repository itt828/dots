pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.ui.theme
import qs.ui.widgets

QsPopupSurface {
    id: root

    required property int screenWidth
    required property int screenHeight
    required property Item keyboardInputHost

    transformOrigin: Item.Top
    entryX: 0
    entryY: -20
    closedScale: 0.96
    readonly property real minimumResultsHeight: 72
    property real resultsHeight: minimumResultsHeight

    function updateResultsHeight(): void {
        if (!shown || SearchService.searching)
            return;
        resultsHeight = Math.min(420, Math.max(minimumResultsHeight, resultsView.estimatedRowsHeight()));
    }

    onShownChanged: {
        Qt.callLater(searchInput.focusInput);
        if (shown)
            Qt.callLater(updateResultsHeight);
    }
    onRevealChanged: if (!shown && reveal <= 0)
        resultsHeight = minimumResultsHeight

    Behavior on height {
        enabled: root.shown && root.progress >= 0.99
        QsNumberAnimation {}
    }

    Connections {
        target: SearchService
        function onResultsChanged(): void {
            Qt.callLater(root.updateResultsHeight);
        }
        function onSearchingChanged(): void {
            if (!SearchService.searching)
                Qt.callLater(root.updateResultsHeight);
        }
    }
    anchors {
        top: parent.top
        topMargin: Theme.belowBar + 42
        horizontalCenter: parent.horizontalCenter
    }
    width: Math.min(664, screenWidth - 32)
    height: Math.max(1, Math.min(screenHeight - anchors.topMargin - 24, 152 + resultsHeight))
    radius: Theme.radiusLarge
    color: Theme.surface
    border.color: Theme.glassOutline
    border.width: 1
    clip: true

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: searchInput.focusInput()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        SearchInput {
            id: searchInput

            Layout.fillWidth: true
            Layout.preferredHeight: 52
            keyboardInputHost: root.keyboardInputHost
            panelShown: root.shown
        }

        SearchScopePicker {
            Layout.fillWidth: true
            categories: SearchService.scopes
            selectedCategory: SearchService.category
            compact: root.width < 525
            onCategorySelected: category => {
                SearchService.setCategory(category);
                searchInput.focusInput();
            }
        }

        SearchResults {
            id: resultsView

            Layout.fillWidth: true
            Layout.fillHeight: true
            results: SearchService.results
            selectedIndex: SearchService.selectedIndex
            panelShown: root.shown
            searching: SearchService.searching
            category: SearchService.category
            hasQuery: SearchService.query.length > 0
            onResultActivated: (index, result) => {
                SearchService.selectedIndex = index;
                SearchService.activate(result);
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "↑↓ 選択   Enter 実行   / 絞り込み一覧   Esc 閉じる"
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }
            Item {
                Layout.fillWidth: true
            }
            Text {
                visible: SearchService.category === "clipboard"
                text: "履歴を消去"
                color: Theme.mustard800
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SearchService.clearClipboard()
                }
            }
        }
    }
}

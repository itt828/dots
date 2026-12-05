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
    required property SearchSession session
    required property string placeholder
    required property string emptyText
    required property string footerActionText

    signal footerActionTriggered

    transformOrigin: Item.Top
    entryX: 0
    entryY: -20
    closedScale: 0.96
    readonly property real minimumResultsHeight: 72
    property real resultsHeight: minimumResultsHeight

    function updateResultsHeight(): void {
        if (!shown || session.searching)
            return;
        resultsHeight = Math.min(420, Math.max(minimumResultsHeight, resultsView.estimatedRowsHeight()));
    }

    onShownChanged: if (shown) {
        Qt.callLater(searchInput.focusInput);
        Qt.callLater(updateResultsHeight);
    }
    onRevealChanged: if (!shown && reveal <= 0)
        resultsHeight = minimumResultsHeight

    Behavior on height {
        enabled: root.shown && root.progress >= 0.99
        QsNumberAnimation {}
    }

    Connections {
        target: root.session
        function onResultsChanged(): void {
            Qt.callLater(root.updateResultsHeight);
        }
        function onSearchingChanged(): void {
            if (!root.session.searching)
                Qt.callLater(root.updateResultsHeight);
        }
    }
    anchors {
        top: parent.top
        topMargin: Theme.belowBar + 42
        horizontalCenter: parent.horizontalCenter
    }
    width: Math.min(664, screenWidth - 32)
    height: Math.max(1, Math.min(screenHeight - anchors.topMargin - 24, content.implicitHeight + 2 * content.anchors.margins))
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
        id: content

        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        SearchInput {
            id: searchInput

            Layout.fillWidth: true
            Layout.preferredHeight: 52
            session: root.session
            placeholder: root.placeholder
        }

        SearchScopePicker {
            Layout.fillWidth: true
            visible: root.session.scopes.length > 0
            categories: root.session.scopes
            selectedCategory: root.session.category
            compact: root.width < 525
            onCategorySelected: category => {
                root.session.setCategory(category);
                searchInput.focusInput();
            }
        }

        SearchResults {
            id: resultsView

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: root.resultsHeight
            results: root.session.results
            selectedIndex: root.session.selectedIndex
            panelShown: root.shown
            searching: root.session.searching
            hasQuery: root.session.query.length > 0
            emptyText: root.emptyText
            onResultActivated: (index, result) => {
                root.session.selectedIndex = index;
                root.session.activate(result);
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.footerActionText.length > 0

            Item {
                Layout.fillWidth: true
            }
            Text {
                text: root.footerActionText
                color: Theme.mustard800
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.footerActionTriggered()
                }
            }
        }
    }
}

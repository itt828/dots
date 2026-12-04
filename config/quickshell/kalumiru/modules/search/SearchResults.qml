pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import Quickshell
import qs.ui.theme
import qs.ui.widgets

ListView {
    id: root

    required property var results
    required property int selectedIndex
    required property bool panelShown
    required property bool searching
    required property string category
    required property bool hasQuery

    signal resultActivated(int index, var result)

    function rowHeight(result: var): int {
        return result.preview ? 88 : 51;
    }

    function estimatedRowsHeight(): real {
        // Keep the panel's existing spacing allowance after the last row.
        return results.reduce((height, result) => height + rowHeight(result) + spacing, 0);
    }

    function resultIcon(kind: string, value: string): string {
        if (kind === "scope")
            kind = ({
                    apps: "app",
                    files: "file",
                    tools: "tool",
                    calc: "calculation"
                })[value] ?? value;
        return ({
                app: Icons.applications,
                file: Icons.folder,
                tool: Icons.cpu,
                calculation: Icons.calculator,
                clipboard: Icons.clipboard,
                "clipboard-image": Icons.clipboard,
                "clipboard-file": Icons.clipboard
            })[kind] ?? Icons.globe;
    }

    function resultLabel(kind: string): string {
        const label = {
            scope: "絞り込み",
            calculation: "コピー",
            app: "アプリ",
            file: "ファイル",
            clipboard: "履歴",
            "clipboard-image": "画像",
            "clipboard-file": "メディア",
            tool: "ツール"
        }[kind];
        return typeof label === "string" ? label : "Web";
    }

    currentIndex: count > 0 ? root.selectedIndex : -1
    onCurrentIndexChanged: if (root.panelShown && currentIndex >= 0)
        positionViewAtIndex(currentIndex, ListView.Contain)
    highlightMoveDuration: Theme.motionFast
    highlightResizeDuration: Theme.motionFast
    highlightMoveVelocity: -1
    highlightResizeVelocity: -1
    highlight: Rectangle {
        radius: 12
        color: Theme.mustard200
        z: 0
    }

    clip: true
    spacing: 3
    model: results
    Controls.ScrollBar.vertical: Controls.ScrollBar {
        policy: Controls.ScrollBar.AsNeeded
    }
    Text {
        anchors.centerIn: parent
        visible: root.results.length === 0
        text: root.searching ? "検索中…" : root.category === "calc" ? "例: = (128 + 32) / 2" : root.hasQuery ? "候補が見つかりません" : "登録済みのアプリ・ツールがありません"
        color: Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeBody
    }
    delegate: Rectangle {
        id: resultRow

        required property var modelData
        required property int index
        width: root.width
        height: root.rowHeight(modelData)
        radius: 12
        color: root.selectedIndex !== index && resultArea.containsMouse ? Theme.hover : "transparent"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 10
            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                visible: !resultRow.modelData.preview
                radius: 12
                color: Theme.hover
                Image {
                    id: appIcon
                    anchors.centerIn: parent
                    width: 25
                    height: 25
                    visible: resultRow.modelData.kind === "app"
                    source: visible ? Quickshell.iconPath(resultRow.modelData.icon || "application-x-executable", "application-x-executable") : ""
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                }
                QsIcon {
                    anchors.centerIn: parent
                    visible: resultRow.modelData.kind !== "app" || appIcon.status === Image.Error
                    icon: root.resultIcon(resultRow.modelData.kind, resultRow.modelData.value)
                    size: 18
                    color: Theme.mustard800
                }
            }
            Rectangle {
                Layout.preferredWidth: 100
                Layout.preferredHeight: 70
                visible: !!resultRow.modelData.preview
                radius: 12
                color: Theme.hover
                clip: true
                Image {
                    anchors.fill: parent
                    source: resultRow.modelData.preview || ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                QsMarqueeText {
                    Layout.fillWidth: true
                    text: resultRow.modelData.title
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeBody
                }
                QsMarqueeText {
                    Layout.fillWidth: true
                    text: resultRow.modelData.subtitle
                    color: Theme.textSecondary
                    elideMode: Text.ElideMiddle
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
            Text {
                text: root.resultLabel(resultRow.modelData.kind)
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSizeSmall
            }
        }
        MouseArea {
            id: resultArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resultActivated(resultRow.index, resultRow.modelData)
        }
    }
}

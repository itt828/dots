pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import Quickshell
import qs.core.ui.foundations
import qs.core.ui.components as Ui

ListView {
    id: root

    required property var results
    required property int selectedIndex
    required property bool panelShown
    required property bool searching
    required property bool hasQuery
    required property string emptyText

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
                    tools: "tool"
                })[value] ?? value;
        return ({
                app: Icons.applications,
                tool: Icons.cpu,
                clipboard: Icons.clipboard,
                "clipboard-image": Icons.clipboard,
                "clipboard-file": Icons.clipboard
            })[kind] ?? Icons.globe;
    }

    function resultLabel(kind: string): string {
        const label = {
            scope: "絞り込み",
            app: "アプリ",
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
    highlightMoveDuration: Tokens.motion.fast
    highlightResizeDuration: Tokens.motion.fast
    highlightMoveVelocity: -1
    highlightResizeVelocity: -1
    highlight: Rectangle {
        radius: Tokens.corner.lg
        color: Colors.selection.item.background
        z: 0

        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: parent.height / 2
            radius: width / 2
            color: Colors.selection.item.indicator
        }
    }

    clip: true
    spacing: Tokens.space.xs
    model: results
    Controls.ScrollBar.vertical: Controls.ScrollBar {
        policy: Controls.ScrollBar.AsNeeded
    }
    Text {
        font.weight: Tokens.font.weight.regular
        anchors.centerIn: parent
        visible: root.results.length === 0
        text: root.searching ? "検索中…" : root.hasQuery ? "候補が見つかりません" : root.emptyText
        color: Colors.content.secondary
        font.family: Tokens.font.family.ui
        font.pixelSize: Tokens.font.size.body
    }
    delegate: Rectangle {
        id: resultRow

        required property var modelData
        required property int index
        width: root.width
        height: root.rowHeight(modelData)
        radius: Tokens.corner.lg
        color: root.selectedIndex !== index && resultArea.containsMouse ? Colors.interaction.backgroundHover : "transparent"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.space.base
            anchors.rightMargin: Tokens.space.base
            spacing: Tokens.space.base
            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                visible: !resultRow.modelData.preview
                radius: Tokens.corner.lg
                color: Colors.surface.inset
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
                Ui.Icon {
                    anchors.centerIn: parent
                    visible: resultRow.modelData.kind !== "app" || appIcon.status === Image.Error
                    icon: root.resultIcon(resultRow.modelData.kind, resultRow.modelData.value)
                    size: Tokens.icon.md
                    color: root.selectedIndex === resultRow.index ? Colors.selection.item.foreground : Colors.content.primary
                }
            }
            Rectangle {
                Layout.preferredWidth: 100
                Layout.preferredHeight: 70
                visible: !!resultRow.modelData.preview
                radius: Tokens.corner.lg
                color: Colors.surface.inset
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
                spacing: Tokens.space.xxs
                Ui.MarqueeText {
                    font.weight: Tokens.font.weight.regular
                    Layout.fillWidth: true
                    text: resultRow.modelData.title
                    color: root.selectedIndex === resultRow.index ? Colors.selection.item.foreground : Colors.content.primary
                    font.family: Tokens.font.family.ui
                    font.pixelSize: Tokens.font.size.body
                }
                Ui.MarqueeText {
                    font.weight: Tokens.font.weight.regular
                    Layout.fillWidth: true
                    text: resultRow.modelData.subtitle
                    color: Colors.content.secondary
                    elideMode: Text.ElideMiddle
                    font.family: Tokens.font.family.ui
                    font.pixelSize: Tokens.font.size.label
                }
            }
            Text {
                font.family: Tokens.font.family.ui
                font.weight: Tokens.font.weight.regular
                text: root.resultLabel(resultRow.modelData.kind)
                color: Colors.content.secondary
                font.pixelSize: Tokens.font.size.label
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

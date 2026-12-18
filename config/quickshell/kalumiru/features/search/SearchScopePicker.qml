pragma ComponentBehavior: Bound
import QtQuick
import qs.design.components as Ui
import qs.design.foundations

Flow {
    id: root

    required property var categories
    required property string selectedCategory
    required property bool compact

    signal categorySelected(string category)

    spacing: Tokens.space.xs
    Repeater {
        model: root.categories
        delegate: Rectangle {
            id: categoryChip

            required property var modelData
            implicitWidth: categoryText.implicitWidth + (root.compact ? 8 : 16)
            implicitHeight: 27
            border.color: root.selectedCategory === modelData.key ? Colors.selection.item.indicator : "transparent"
            border.width: Tokens.stroke.border
            radius: Tokens.corner.sm
            color: root.selectedCategory === modelData.key ? Colors.selection.item.background : categoryArea.containsMouse ? Colors.interaction.backgroundHover : Colors.surface.inset
            scale: categoryArea.pressed ? 0.96 : 1
            Behavior on scale {
                Ui.NumberAnimation {
                    duration: Motion.fast
                }
            }
            Text {
                id: categoryText
                font.weight: Typography.weight.regular
                anchors.centerIn: parent
                text: {
                    const category = categoryChip.modelData;
                    return category.prefix ? category.prefix + "  " + category.label : category.label;
                }
                color: root.selectedCategory === categoryChip.modelData.key ? Colors.selection.item.foreground : Colors.content.secondary
                font.family: Typography.family.ui
                font.pixelSize: Typography.size.label
            }
            MouseArea {
                id: categoryArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.categorySelected(categoryChip.modelData.key)
            }
        }
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import qs.ui.theme
import qs.ui.widgets

Flow {
    id: root

    required property var categories
    required property string selectedCategory
    required property bool compact

    signal categorySelected(string category)

    spacing: 5
    Repeater {
        model: root.categories
        delegate: Rectangle {
            id: categoryChip

            required property var modelData
            implicitWidth: categoryText.implicitWidth + (root.compact ? 8 : 16)
            implicitHeight: 27
            radius: 7
            color: root.selectedCategory === modelData.key ? Theme.mustard200 : categoryArea.containsMouse ? Theme.hover : Theme.bgTertiary
            scale: categoryArea.pressed ? 0.96 : 1
            Behavior on scale {
                QsNumberAnimation {
                    duration: Theme.motionFast
                }
            }
            Text {
                id: categoryText
                anchors.centerIn: parent
                text: {
                    const category = categoryChip.modelData;
                    return category.prefix ? category.prefix + "  " + category.label : category.label;
                }
                color: root.selectedCategory === categoryChip.modelData.key ? Theme.mustard800 : Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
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

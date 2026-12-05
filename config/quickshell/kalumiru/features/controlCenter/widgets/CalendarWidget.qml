pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.core.ui.foundations

Rectangle {
    id: root

    property date currentDate: new Date()
    readonly property int year: currentDate.getFullYear()
    readonly property int month: currentDate.getMonth()

    function getDaysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate();
    }

    function getFirstDayOffset(year, month) {
        return new Date(year, month, 1).getDay();
    }

    Layout.fillWidth: true
    implicitHeight: 350
    color: Colors.surface.panel
    radius: Tokens.corner.lg
    border.color: Colors.border.control
    border.width: Tokens.stroke.border

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.space.xl
        spacing: Tokens.space.lg

        RowLayout {
            Layout.fillWidth: true

            ColumnLayout {
                spacing: Tokens.space.xxs

                Text {
                    font.family: Tokens.font.family.ui
                    text: Qt.formatDate(root.currentDate, "dddd")
                    color: Colors.content.secondary
                    font.pixelSize: Tokens.font.size.label
                    font.weight: Tokens.font.weight.medium
                }

                Text {
                    font.family: Tokens.font.family.ui
                    text: Qt.formatDate(root.currentDate, "MMMM d")
                    color: Colors.content.primary
                    font.pixelSize: Tokens.font.size.display
                    font.weight: Tokens.font.weight.semibold
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Rectangle {
                implicitWidth: monthLabel.implicitWidth + 24
                implicitHeight: 32
                radius: Tokens.corner.xl
                color: Colors.surface.inset

                Text {
                    id: monthLabel
                    font.family: Tokens.font.family.ui
                    anchors.centerIn: parent
                    text: Qt.formatDate(root.currentDate, "MMMM yyyy")
                    color: Colors.content.primary
                    font.pixelSize: Tokens.font.size.label
                    font.weight: Tokens.font.weight.semibold
                }
            }
        }

        GridLayout {
            id: weekGrid

            Layout.fillWidth: true
            columns: 7
            columnSpacing: Tokens.space.sm
            uniformCellWidths: true

            Repeater {
                model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

                delegate: Text {
                    font.family: Tokens.font.family.ui
                    required property string modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: 22
                    text: modelData
                    color: Colors.content.secondary
                    font.pixelSize: Tokens.font.size.caption
                    font.weight: Tokens.font.weight.medium
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        GridLayout {
            id: calendarGrid

            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            columnSpacing: Tokens.space.sm
            rowSpacing: Tokens.space.xs
            uniformCellWidths: true

            Repeater {
                model: root.getFirstDayOffset(root.year, root.month)

                delegate: Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                }
            }

            Repeater {
                model: root.getDaysInMonth(root.year, root.month)

                delegate: Rectangle {
                    required property int index

                    readonly property bool isToday: index + 1 === root.currentDate.getDate()

                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: Tokens.corner.md
                    color: isToday ? Colors.selection.item.background : dayArea.containsMouse ? Colors.interaction.backgroundHover : "transparent"

                    Text {
                        font.family: Tokens.font.family.ui
                        anchors.centerIn: parent
                        text: parent.index + 1
                        color: parent.isToday ? Colors.selection.item.foreground : Colors.content.primary
                        font.pixelSize: Tokens.font.size.body
                        font.weight: parent.isToday ? Tokens.font.weight.semibold : Tokens.font.weight.regular
                    }

                    MouseArea {
                        id: dayArea
                        anchors.fill: parent
                        hoverEnabled: true
                    }
                }
            }
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.currentDate = new Date()
    }
}

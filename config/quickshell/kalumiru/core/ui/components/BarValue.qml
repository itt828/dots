import QtQuick
import qs.core.ui.foundations
import QtQuick.Layouts

Item {
    id: root

    property real value: 0.0
    property string iconName: ""
    property string labelText: ""
    property bool showLabel: false

    property color progressColor: Colors.progress.fill
    property color trackColor: Colors.progress.track

    property real iconSize: 16

    width: column.width
    height: column.height
    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        spacing: Tokens.space.xs
        anchors.centerIn: parent

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.space.sm

            Icon {
                visible: root.iconName !== ""
                icon: root.iconName
                size: root.iconSize
                Layout.alignment: Qt.AlignVCenter
                color: root.progressColor
            }

            Text {
                font.pixelSize: Tokens.font.size.body
                font.weight: Tokens.font.weight.regular
                font.family: Tokens.font.family.ui
                visible: root.showLabel
                text: root.labelText
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.minimumWidth: 30
            Layout.preferredHeight: 2
            color: root.trackColor
            radius: Tokens.corner.xs

            Rectangle {
                width: parent.width * Math.min(Math.max(root.value, 0.0), 1.0)
                Behavior on width {
                    NumberAnimation {}
                }
                height: parent.height
                color: root.progressColor
                radius: Tokens.corner.xs
            }
        }
    }
}

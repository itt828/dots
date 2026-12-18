import QtQuick
import QtQuick.Layouts
import qs.design.foundations

Rectangle {
    Layout.fillWidth: true
    implicitHeight: content.implicitHeight + 24
    radius: Tokens.corner.md
    color: Colors.surface.panel

    RowLayout {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            margins: Tokens.space.lg
        }
        spacing: Tokens.space.lg

        Rectangle {
            Layout.preferredWidth: 42
            Layout.preferredHeight: 42
            radius: Tokens.corner.md
            color: ScreenTools.pickedColor !== "" ? ScreenTools.pickedColor : Colors.surface.inset
            border.width: Tokens.stroke.border
            border.color: Colors.border.control
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.xs

            Text {
                font.pixelSize: Typography.size.body
                font.family: Typography.family.ui
                Layout.fillWidth: true
                text: "カラーピッカー"
                color: Colors.content.primary
                font.weight: Typography.weight.bold
            }

            Text {
                font.weight: Typography.weight.regular
                font.family: Typography.family.ui
                Layout.fillWidth: true
                text: ScreenTools.pickerStatus
                color: ScreenTools.pickerBusy ? Colors.status.info.foreground : Colors.content.secondary
                font.pixelSize: Typography.size.label
                wrapMode: Text.Wrap
            }
        }

        Text {
            font.pixelSize: Typography.size.body
            font.family: Typography.family.ui
            text: ScreenTools.pickerBusy ? "…" : "実行"
            color: ScreenTools.pickerBusy ? Colors.content.disabled : Colors.status.info.foreground
            font.weight: Typography.weight.bold
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: !ScreenTools.pickerBusy
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: ScreenTools.pickColor()
    }
}

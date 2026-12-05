import QtQuick
import QtQuick.Layouts
import qs.ui.theme

Rectangle {
    id: root

    required property var controlCenterService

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
            color: root.controlCenterService.pickedColor !== "" ? root.controlCenterService.pickedColor : Colors.surface.inset
            border.width: Tokens.stroke.border
            border.color: Colors.border.control
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.xs

            Text {
                font.pixelSize: Tokens.font.size.body
                font.family: Tokens.font.family.ui
                Layout.fillWidth: true
                text: "カラーピッカー"
                color: Colors.content.primary
                font.weight: Tokens.font.weight.bold
            }

            Text {
                font.weight: Tokens.font.weight.regular
                font.family: Tokens.font.family.ui
                Layout.fillWidth: true
                text: root.controlCenterService.pickerStatus
                color: root.controlCenterService.pickerBusy ? Colors.status.info.foreground : Colors.content.secondary
                font.pixelSize: Tokens.font.size.label
                wrapMode: Text.Wrap
            }
        }

        Text {
            font.pixelSize: Tokens.font.size.body
            font.family: Tokens.font.family.ui
            text: root.controlCenterService.pickerBusy ? "…" : "実行"
            color: root.controlCenterService.pickerBusy ? Colors.content.disabled : Colors.status.info.foreground
            font.weight: Tokens.font.weight.bold
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: !root.controlCenterService.pickerBusy
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.controlCenterService.pickColor()
    }
}

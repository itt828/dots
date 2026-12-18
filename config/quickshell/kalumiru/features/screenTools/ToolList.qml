import QtQuick
import QtQuick.Layouts
import qs.design.foundations

ColumnLayout {
    spacing: Tokens.space.base

    Text {
        font.family: Typography.family.ui
        text: "ツール"
        color: Colors.content.primary
        font.weight: Typography.weight.bold
        font.pixelSize: Typography.size.subtitle
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: toolContent.implicitHeight + 24
        radius: Tokens.corner.md
        color: Colors.surface.panel

        RowLayout {
            id: toolContent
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
                color: Colors.status.info.background

                Text {
                    font.family: Typography.family.ui
                    anchors.centerIn: parent
                    text: "QR"
                    color: Colors.status.info.foreground
                    font.weight: Typography.weight.bold
                    font.pixelSize: Typography.size.body
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.xs

                Text {
                    font.pixelSize: Typography.size.body
                    font.family: Typography.family.ui
                    Layout.fillWidth: true
                    text: "QRコードを範囲から読み取る"
                    color: Colors.content.primary
                    font.weight: Typography.weight.bold
                }

                Text {
                    font.weight: Typography.weight.regular
                    font.family: Typography.family.ui
                    Layout.fillWidth: true
                    text: ScreenTools.qrStatus
                    color: ScreenTools.qrBusy ? Colors.status.info.foreground : Colors.content.secondary
                    font.pixelSize: Typography.size.label
                    wrapMode: Text.Wrap
                }
            }

            Text {
                font.pixelSize: Typography.size.body
                font.family: Typography.family.ui
                text: ScreenTools.qrBusy ? "…" : "実行"
                color: ScreenTools.qrBusy ? Colors.content.disabled : Colors.status.info.foreground
                font.weight: Typography.weight.bold
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !ScreenTools.qrBusy && !ScreenTools.qrSelecting
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: ScreenTools.startQrSelection()
        }
    }

    ColorPicker {}

    Text {
        font.weight: Typography.weight.regular
        font.family: Typography.family.ui
        Layout.fillWidth: true
        text: "範囲・色の選択をキャンセルするには Esc キーを押します。"
        color: Colors.content.secondary
        font.pixelSize: Typography.size.label
        wrapMode: Text.Wrap
    }

    Item {
        Layout.fillHeight: true
    }
}

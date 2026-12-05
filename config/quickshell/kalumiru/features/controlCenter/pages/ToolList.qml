import QtQuick
import QtQuick.Layouts
import qs.ui.foundations
import qs.features.controlCenter.widgets
import qs.app

ColumnLayout {
    id: root

    required property var screenTools
    spacing: Tokens.space.base

    Text {
        font.family: Tokens.font.family.ui
        text: "ツール"
        color: Colors.content.primary
        font.weight: Tokens.font.weight.bold
        font.pixelSize: Tokens.font.size.subtitle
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
                    font.family: Tokens.font.family.ui
                    anchors.centerIn: parent
                    text: "QR"
                    color: Colors.status.info.foreground
                    font.weight: Tokens.font.weight.bold
                    font.pixelSize: Tokens.font.size.body
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.xs

                Text {
                    font.pixelSize: Tokens.font.size.body
                    font.family: Tokens.font.family.ui
                    Layout.fillWidth: true
                    text: "QRコードを範囲から読み取る"
                    color: Colors.content.primary
                    font.weight: Tokens.font.weight.bold
                }

                Text {
                    font.weight: Tokens.font.weight.regular
                    font.family: Tokens.font.family.ui
                    Layout.fillWidth: true
                    text: root.screenTools.qrStatus
                    color: root.screenTools.qrBusy ? Colors.status.info.foreground : Colors.content.secondary
                    font.pixelSize: Tokens.font.size.label
                    wrapMode: Text.Wrap
                }
            }

            Text {
                font.pixelSize: Tokens.font.size.body
                font.family: Tokens.font.family.ui
                text: root.screenTools.qrBusy ? "…" : "実行"
                color: root.screenTools.qrBusy ? Colors.content.disabled : Colors.status.info.foreground
                font.weight: Tokens.font.weight.bold
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !root.screenTools.qrBusy && !root.screenTools.qrSelecting
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                Actions.trigger("screen.qr", "", "");
            }
        }
    }

    ColorPicker {
        screenTools: root.screenTools
    }

    Text {
        font.weight: Tokens.font.weight.regular
        font.family: Tokens.font.family.ui
        Layout.fillWidth: true
        text: "範囲・色の選択をキャンセルするには Esc キーを押します。"
        color: Colors.content.secondary
        font.pixelSize: Tokens.font.size.label
        wrapMode: Text.Wrap
    }

    Item {
        Layout.fillHeight: true
    }
}

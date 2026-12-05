import QtQuick
import qs.core.ui.foundations
import QtQuick.Shapes
import QtQuick.Layouts

Item {
    id: root

    property real value: 0.0
    property string iconName: ""
    property string labelText: ""
    property bool showLabel: false

    property color color: Colors.content.primary
    property color progressColor: Colors.progress.fill
    property color trackColor: Colors.progress.track
    property real strokeWidth: 3

    width: showLabel ? row.width : size
    height: size

    property real size: 24
    property real iconSize: size * 0.55

    RowLayout {
        id: row
        spacing: Tokens.space.sm
        anchors.verticalCenter: parent.verticalCenter

        Item {
            Layout.preferredWidth: root.size
            Layout.preferredHeight: root.size

            Shape {
                id: shape
                anchors.fill: parent
                layer.enabled: true
                layer.samples: 4

                ShapePath {
                    strokeColor: root.trackColor
                    strokeWidth: root.strokeWidth
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: root.size / 2
                        centerY: root.size / 2
                        radiusX: (root.size / 2) - (root.strokeWidth / 2)
                        radiusY: (root.size / 2) - (root.strokeWidth / 2)
                        startAngle: 0
                        sweepAngle: 360
                    }
                }

                ShapePath {
                    strokeColor: root.progressColor
                    strokeWidth: root.strokeWidth
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: root.size / 2
                        centerY: root.size / 2
                        radiusX: (root.size / 2) - (root.strokeWidth / 2)
                        radiusY: (root.size / 2) - (root.strokeWidth / 2)
                        startAngle: -90
                        sweepAngle: 360 * root.value
                        Behavior on sweepAngle {
                            NumberAnimation {}
                        }
                    }
                }
            }

            Icon {
                anchors.centerIn: parent
                icon: root.iconName
                size: root.iconSize
                color: root.progressColor
            }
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
}

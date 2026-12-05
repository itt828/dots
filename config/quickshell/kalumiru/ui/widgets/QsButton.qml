import QtQuick
import qs.ui.theme

Rectangle {
    id: root

    enum Variant {
        Secondary,
        Primary,
        Ghost,
        Destructive
    }

    property string text: ""
    property string icon: ""
    property string toolTip: ""
    property bool checkable: false
    property bool highlighted: false
    property bool drawSelectionBackground: true
    property int horizontalPadding: Tokens.space.xl
    property int labelSize: Tokens.font.size.body
    property real maximumTextWidth: -1
    property int variant: QsButton.Secondary
    signal clicked

    readonly property bool iconOnly: text === "" && icon !== ""
    readonly property bool primary: variant === QsButton.Primary
    readonly property bool destructive: variant === QsButton.Destructive

    implicitWidth: iconOnly ? 36 : content.implicitWidth + horizontalPadding * 2
    implicitHeight: 36
    radius: Tokens.corner.sm
    scale: Tokens.motion.enabled && area.pressed ? 0.96 : 1
    color: {
        if (!enabled)
            return Colors.interaction.backgroundDisabled;
        if (primary || destructive) {
            const actionColors = destructive ? Colors.action.destructive : Colors.action.primary;
            return area.pressed ? actionColors.backgroundPressed : area.containsMouse ? actionColors.backgroundHover : actionColors.background;
        }
        if (highlighted)
            return drawSelectionBackground ? Colors.selection.item.background : "transparent";
        if (area.pressed)
            return Colors.interaction.backgroundPressed;
        return variant === QsButton.Ghost ? "transparent" : Colors.surface.control;
    }
    border.width: enabled && ((highlighted && drawSelectionBackground) || (variant === QsButton.Secondary && !iconOnly)) ? Tokens.stroke.border : 0
    border.color: highlighted ? Colors.selection.item.indicator : Colors.border.control

    Rectangle {
        anchors.fill: parent
        anchors.margins: -Tokens.stroke.focusOutset
        radius: root.radius + Tokens.stroke.focusOutset
        visible: root.activeFocus
        color: "transparent"
        border.width: Tokens.stroke.focus
        border.color: Colors.focus.ring
    }
    activeFocusOnTab: true
    Accessible.role: checkable ? Accessible.CheckBox : Accessible.Button
    Accessible.name: text || toolTip
    Accessible.checkable: checkable
    Accessible.checked: checkable && highlighted
    Accessible.onPressAction: if (root.enabled)
        root.clicked()
    Accessible.onToggleAction: if (root.enabled)
        root.clicked()

    QsHoverBackground {
        hovered: root.enabled && area.containsMouse && !area.pressed && !root.primary && !root.destructive && !root.highlighted
        radius: root.radius
        anchors.margins: root.border.width
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Tokens.space.md

        QsIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            icon: root.icon
            size: Tokens.icon.md
            color: label.color
        }
        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            visible: root.text !== ""
            text: root.text
            textFormat: Text.PlainText
            width: root.maximumTextWidth < 0 ? implicitWidth : Math.min(implicitWidth, root.maximumTextWidth)
            elide: Text.ElideRight
            color: {
                if (!root.enabled)
                    return Colors.content.disabled;
                if (root.destructive)
                    return Colors.action.destructive.foreground;
                if (root.primary)
                    return Colors.action.primary.foreground;
                return root.highlighted ? Colors.selection.item.foreground : Colors.content.primary;
            }
            font.family: Tokens.font.family.ui
            font.pixelSize: root.labelSize
            font.weight: Tokens.font.weight.medium
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    QsToolTip {
        text: root.toolTip
        hovered: root.toolTip !== "" && area.containsMouse
    }
    Behavior on scale {
        QsNumberAnimation {
            duration: Tokens.motion.fast
        }
    }
}

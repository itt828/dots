pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Controls
import qs.core.ui.foundations

Controls.ComboBox {
    id: root

    implicitWidth: 120
    implicitHeight: 32
    hoverEnabled: true
    font.family: Tokens.font.family.ui
    font.pixelSize: Tokens.font.size.label
    leftPadding: Tokens.space.md
    rightPadding: Tokens.space.xxl
    topPadding: Tokens.space.xs
    bottomPadding: Tokens.space.xs
    onEnabledChanged: if (!enabled && popup.visible)
        popup.close()

    background: Rectangle {
        color: !root.enabled ? Colors.interaction.backgroundDisabled : root.pressed ? Colors.interaction.backgroundPressed : root.hovered ? Colors.interaction.backgroundHover : Colors.surface.control
        radius: Tokens.corner.sm
        border.color: root.activeFocus ? Colors.focus.ring : Colors.border.control
        border.width: root.activeFocus ? Tokens.stroke.focus : Tokens.stroke.border
    }

    contentItem: MarqueeText {
        text: root.displayText
        font: root.font
        color: root.enabled ? Colors.content.primary : Colors.content.disabled
        hovered: root.hovered && !root.popup.visible
    }

    indicator: Icon {
        icon: Icons.caretDown
        size: Tokens.icon.xxs
        color: Colors.content.secondary
        x: root.width - width - 7
        y: Math.round((root.height - height) / 2)
    }

    delegate: Controls.ItemDelegate {
        id: option

        required property int index

        width: root.popup.availableWidth
        height: 32
        hoverEnabled: true
        highlighted: root.highlightedIndex === index
        text: root.textAt(index)
        horizontalPadding: Tokens.space.md
        verticalPadding: Tokens.space.xs

        background: Rectangle {
            radius: Tokens.corner.sm
            color: option.index === root.currentIndex ? Colors.selection.item.background : option.highlighted || option.hovered ? Colors.interaction.backgroundHover : "transparent"
            border.width: option.index === root.currentIndex ? Tokens.stroke.border : 0
            border.color: Colors.selection.item.indicator
        }

        contentItem: MarqueeText {
            text: option.text
            font: root.font
            color: option.index === root.currentIndex ? Colors.selection.item.foreground : Colors.content.primary
            hovered: option.hovered
        }
    }

    popup: Controls.Popup {
        y: root.height + 3
        width: root.width
        height: Math.min(224, choices.contentHeight + padding * 2)
        padding: Tokens.space.xs
        margins: Tokens.space.md

        background: Rectangle {
            radius: Tokens.corner.sm
            color: Colors.surface.floating
            border.color: Colors.border.subtle
        }

        contentItem: ListView {
            id: choices
            clip: true
            model: root.popup.visible ? root.delegateModel : null
            currentIndex: root.highlightedIndex
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollIndicator.vertical: Controls.ScrollIndicator {}
        }
    }
}

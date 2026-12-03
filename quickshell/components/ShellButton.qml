pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core"

Rectangle {
    id: root

    property string label: ""
    property string iconGlyph: ""
    property string variant: "secondary" // "primary" | "secondary" | "ghost"
    property bool active: false

    signal clicked()

    readonly property bool hovered: mouseArea.containsMouse
    readonly property bool pressed: mouseArea.pressed

    implicitWidth: rowLayout.implicitWidth + Theme.spaceLg * 1.5
    implicitHeight: 36
    radius: height / 2
    border.width: 0

    color: {
        if (variant === "primary") return Theme.accent;
        if (variant === "ghost") return (hovered || active) ? Theme.surfaceCardHover : Theme.withAlpha(Theme.surfaceCardHover, 0.0);
        return (hovered || active) ? Theme.surfaceCardHover : Theme.surfaceElevated;
    }

    scale: pressed ? 0.93 : (hovered ? 1.035 : 1.0)

    Behavior on scale {
        NumberAnimation {
            duration: root.pressed ? Theme.animFast : Theme.animNormal
            easing.type: root.pressed ? Easing.OutQuad : Easing.OutBack
            easing.overshoot: Theme.animSpringOvershoot
        }
    }
    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

    // Soft hover sheen overlay (avoids click color flash)
    Rectangle {
        anchors.fill: parent
        anchors.margins: root.border.width
        radius: Math.max(0, parent.radius - root.border.width)
        color: root.variant === "primary" ? Theme.textOnAccent : Theme.accent
        opacity: root.hovered && !root.pressed ? (root.variant === "primary" ? 0.12 : 0.08) : 0.0

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
    }

    RowLayout {
        id: rowLayout
        anchors.centerIn: parent
        spacing: Theme.spaceSm

        StyledText {
            visible: root.iconGlyph.length > 0
            text: root.iconGlyph
            mono: true
            font.pixelSize: 13
            color: root.variant === "primary" ? Theme.textOnAccent : (root.active || root.hovered ? Theme.accent : Theme.textSecondary)
            scale: root.hovered ? 1.08 : 1.0

            Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }
            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        }

        StyledText {
            visible: root.label.length > 0
            text: root.label
            font.pixelSize: 13
            font.weight: root.variant === "primary" || root.active ? Font.DemiBold : Font.Medium
            color: root.variant === "primary" ? Theme.textOnAccent : Theme.textPrimary
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

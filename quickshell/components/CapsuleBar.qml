pragma ComponentBehavior: Bound

import QtQuick
import "../core"

Item {
    id: root

    property real value: 0
    property real from: 0
    property real to: 100
    property real stepSize: 0
    property bool interactive: true
    property bool wheelEnabled: false
    property bool hoverEffects: true
    property bool showFill: true
    property bool dimmed: false
    property color accentColor: Theme.accent
    property color accentColorEnd: Theme.accentAlt
    property int barHeight: 40
    property int fillInset: 5
    property real hoverScale: 1.006
    property real dragScale: 1.015

    signal moved(real newValue)
    signal scrolled(int direction)

    property real _dragRatio: -1
    readonly property int effectiveBorder: Theme.borderWidth
    readonly property int effectiveInset: effectiveBorder > 0 ? effectiveBorder : fillInset
    readonly property int effectiveHeight: Math.max(barHeight, effectiveBorder * 2 + 12)
    readonly property bool hovered: barMouse.containsMouse && interactive
    readonly property bool dragging: barMouse.pressed && interactive
    readonly property real valueRatio: to > from
        ? Math.max(0.0, Math.min(1.0, (value - from) / (to - from)))
        : 0.0
    readonly property real visualRatio: dragging && _dragRatio >= 0 ? _dragRatio : valueRatio

    implicitHeight: effectiveHeight + 4

    function updateFromX(posX: real): void {
        if (!interactive || track.width <= 0 || to <= from)
            return;
        const capInset = effectiveInset + (track.height - effectiveInset * 2) / 2;
        const travel = Math.max(1, track.width - capInset * 2);
        const norm = Math.max(0.0, Math.min(1.0, (posX - capInset) / travel));
        let raw = from + norm * (to - from);
        if (stepSize > 0)
            raw = Math.round(raw / stepSize) * stepSize;
        const clamped = Math.max(from, Math.min(to, raw));
        const fixed = Number(clamped.toFixed(4));
        root._dragRatio = (stepSize >= 0.5 && to > from)
            ? Math.max(0.0, Math.min(1.0, (fixed - from) / (to - from)))
            : norm;
        if (fixed !== root.value)
            root.moved(fixed);
    }

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: root.effectiveHeight
        radius: height / 2
        color: root.dragging
            ? Theme.surfaceElevated
            : (root.hovered ? Theme.withAlpha(Theme.surfaceElevated, 0.92) : Theme.surfaceInput)
        border.width: root.effectiveBorder
        border.color: root.dragging
            ? Theme.withAlpha(root.accentColor, 0.8)
            : (root.hovered ? Theme.withAlpha(Theme.borderStrong, 0.85) : Theme.withAlpha(Theme.borderSubtle, 0.7))
        scale: root.dragging ? root.dragScale : (root.hovered && root.hoverEffects ? root.hoverScale : 1.0)

        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        Behavior on border.width { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
        Behavior on border.color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutBack
                easing.overshoot: Theme.animSpringOvershoot
            }
        }

        // Concentric inner liquid capsule fill
        Rectangle {
            id: fill
            readonly property real minCap: height
            readonly property real maxCap: Math.max(minCap, track.width - root.effectiveInset * 2)
            property real animatedRatio: root.visualRatio

            Behavior on animatedRatio {
                NumberAnimation {
                    duration: Theme.animationsOn ? (root.dragging ? 55 : Theme.animNormal) : 0
                    easing.type: Easing.OutCubic
                }
            }

            anchors.left: parent.left
            anchors.leftMargin: root.effectiveInset
            anchors.top: parent.top
            anchors.topMargin: root.effectiveInset
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.effectiveInset
            width: root.showFill ? (minCap + (maxCap - minCap) * animatedRatio) : 0
            visible: width > 0
            radius: height / 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0.0
                    color: root.dimmed
                        ? Theme.withAlpha(Theme.textMuted, 0.45)
                        : root.accentColor
                }
                GradientStop {
                    position: 1.0
                    color: root.dimmed
                        ? Theme.withAlpha(Theme.textMuted, 0.30)
                        : root.accentColorEnd
                }
            }

            // Soft top gel highlight
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: Math.max(5, Math.round(parent.height * 0.28))
                anchors.rightMargin: anchors.leftMargin
                anchors.topMargin: Math.max(2, Math.round(parent.height * 0.12))
                height: Math.max(4, Math.round(parent.height * 0.28))
                radius: height / 2
                color: "#FFFFFF"
                opacity: root.dimmed ? 0.06 : (root.dragging ? 0.24 : 0.16)

                Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
            }

            // Subtle sheen on hover/drag
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.textOnAccent
                opacity: root.dragging ? 0.10 : (root.hovered && root.hoverEffects ? 0.05 : 0.0)

                Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
            }
        }
    }

    MouseArea {
        id: barMouse
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        enabled: root.interactive || root.wheelEnabled
        acceptedButtons: Qt.LeftButton
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: mouse => root.updateFromX(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                root.updateFromX(mouse.x);
        }
        onReleased: root._dragRatio = -1
        onCanceled: root._dragRatio = -1
        onWheel: wheel => {
            if (!root.wheelEnabled) {
                wheel.accepted = false;
                return;
            }
            const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
            if (delta !== 0) {
                root.scrolled(delta > 0 ? 1 : -1);
                wheel.accepted = true;
            }
        }
    }
}

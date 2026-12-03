pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core"

Item {
    id: root

    property bool showContainer: false
    property int fontSize: 13
    property int maxWidth: 0
    property int horizontalPad: showContainer ? 20 : 8
    property int contentSpacing: 6
    property int acceptedButtons: Qt.LeftButton | Qt.RightButton
    property bool wheelEnabled: false
    property bool interactive: true
    property bool clampToWidth: false

    default property alias content: contentRow.data

    signal clicked(var mouse)
    signal wheeled(var wheel)

    readonly property bool hovered: pillMouse.containsMouse
    readonly property bool pressed: pillMouse.pressed
    readonly property int computedWidth: maxWidth > 0
        ? Math.min(maxWidth, contentRow.implicitWidth + horizontalPad)
        : (contentRow.implicitWidth + horizontalPad)

    implicitWidth: pill.implicitWidth
    implicitHeight: pill.implicitHeight

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: root.computedWidth + (root.showContainer ? Theme.borderWidth * 2 : 0)
        implicitHeight: Math.max(28, Math.ceil((root.fontSize + 14) / 2) * 2) + (root.showContainer ? Theme.borderWidth * 2 : 0)
        width: root.clampToWidth ? Math.min(implicitWidth, Math.max(0, root.width)) : implicitWidth
        height: implicitHeight
        radius: height / 2
        clip: root.maxWidth > 0
        border.width: root.showContainer ? Theme.borderWidth : 0
        border.color: Theme.withAlpha(Theme.borderSubtle, 0.7)

        color: {
            if (!root.showContainer)
                return Theme.withAlpha(Theme.textPrimary, (root.hovered && root.interactive) ? 0.08 : 0.0);
            return root.hovered && root.interactive
                ? Theme.surfaceCardHover
                : Theme.withAlpha(Theme.surfaceElevated, 0.55);
        }

        scale: root.interactive ? (root.pressed ? 0.93 : (root.hovered ? 1.04 : 1.0)) : 1.0

        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        Behavior on scale {
            NumberAnimation {
                duration: root.pressed ? Theme.animFast : Theme.animNormal
                easing.type: root.pressed ? Easing.OutQuad : Easing.OutBack
                easing.overshoot: Theme.animSpringOvershoot
            }
        }
        Behavior on implicitWidth {
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutCubic
            }
        }

        RowLayout {
            id: contentRow
            anchors.centerIn: parent
            width: root.maxWidth > 0
                ? Math.min(implicitWidth, Math.max(0, pill.width - root.horizontalPad - (root.showContainer ? Theme.borderWidth * 2 : 0)))
                : implicitWidth
            spacing: root.contentSpacing
        }

        MouseArea {
            id: pillMouse
            anchors.fill: parent
            hoverEnabled: root.interactive
            enabled: root.interactive || root.wheelEnabled || root.acceptedButtons !== Qt.NoButton
            acceptedButtons: root.acceptedButtons
            cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: mouse => root.clicked(mouse)
            onWheel: wheel => {
                if (!root.wheelEnabled) {
                    wheel.accepted = false;
                    return;
                }
                root.wheeled(wheel);
            }
        }
    }
}

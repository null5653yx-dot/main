pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core"

ColumnLayout {
    id: root

    property string label: ""
    property string description: ""
    property real value: 0.5
    property real from: 0.0
    property real to: 1.0
    property real stepSize: 0.01
    property string displayValue: value.toFixed(2)

    signal moved(real newValue)

    Layout.fillWidth: true
    spacing: Theme.spaceSm

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceSm

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                text: root.label
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            StyledText {
                visible: root.description.length > 0
                text: root.description
                font.pixelSize: 12
                color: Theme.textSecondary
                wrapMode: Text.WordWrap
                elide: Text.ElideNone
                Layout.fillWidth: true
            }
        }

        Rectangle {
            radius: Theme.radiusXs
            color: capsule.dragging ? Theme.accentSoft : Theme.surfaceElevated
            border.width: 0
            implicitWidth: valText.implicitWidth + 14
            implicitHeight: 24
            scale: capsule.dragging ? 1.08 : 1.0

            Behavior on scale {
                NumberAnimation {
                    duration: Theme.animNormal
                    easing.type: Easing.OutBack
                    easing.overshoot: Theme.animSpringOvershoot
                }
            }
            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

            StyledText {
                id: valText
                anchors.centerIn: parent
                text: root.displayValue
                mono: true
                font.pixelSize: 12
                color: Theme.accent
            }
        }
    }

    CapsuleBar {
        id: capsule
        Layout.fillWidth: true
        from: root.from
        to: root.to
        stepSize: root.stepSize
        value: root.value
        barHeight: 40
        fillInset: 5
        hoverScale: 1.006
        dragScale: 1.015
        onMoved: nextVal => root.moved(nextVal)
    }
}

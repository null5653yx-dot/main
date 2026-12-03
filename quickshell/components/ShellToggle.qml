pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core"

Item {
    id: root

    property string label: ""
    property string description: ""
    property bool checked: false

    signal toggled(bool value)

    readonly property bool hovered: toggleMouse.containsMouse
    readonly property bool pressed: toggleMouse.pressed

    Layout.fillWidth: true
    implicitHeight: Math.max(36, textCol.implicitHeight)

    RowLayout {
        anchors.fill: parent
        spacing: Theme.spaceMd

        ColumnLayout {
            id: textCol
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
            id: track
            Layout.preferredHeight: 28
            Layout.preferredWidth: 52
            radius: height / 2
            border.width: 0
            color: root.hovered ? Theme.surfaceCardHover : Theme.surfaceElevated
            scale: root.pressed ? 0.92 : (root.hovered ? 1.05 : 1.0)

            Behavior on scale {
                NumberAnimation {
                    duration: root.pressed ? Theme.animFast : Theme.animNormal
                    easing.type: root.pressed ? Easing.OutQuad : Easing.OutBack
                    easing.overshoot: Theme.animSpringOvershoot
                }
            }
            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

            // Checked gradient fill + subtle top gel highlight (matches CapsuleBar)
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                opacity: root.checked ? 1.0 : 0.0

                Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.accent }
                    GradientStop { position: 1.0; color: Theme.accentAlt }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    anchors.topMargin: 2.5
                    height: 5
                    radius: 2.5
                    color: "#FFFFFF"
                    opacity: root.hovered ? 0.22 : 0.16

                    Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                }
            }

            // Soft jelly thumb with symmetric 0..1 travel so on/off animations match identically
            Rectangle {
                id: thumb
                property real pos: root.checked ? 1.0 : 0.0
                Behavior on pos {
                    NumberAnimation {
                        duration: Theme.animGlide
                        easing.type: Easing.OutBack
                        easing.overshoot: Theme.animSpringOvershoot
                    }
                }

                readonly property int baseThumb: track.height - 6
                width: root.pressed ? (baseThumb + 5) : (root.hovered ? (baseThumb + 1) : baseThumb)
                height: root.pressed ? (baseThumb - 2) : baseThumb
                radius: height / 2
                anchors.verticalCenter: parent.verticalCenter
                x: 3 + pos * (parent.width - width - 6)
                color: root.checked ? Theme.textOnAccent : Theme.textSecondary

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutBack
                        easing.overshoot: Theme.animSpringOvershoot
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
            }
        }
    }

    MouseArea {
        id: toggleMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core"

Rectangle {
    id: root

    required property var preset
    property bool active: false

    signal selected(string presetId)

    readonly property bool hovered: cardMouse.containsMouse
    readonly property bool pressed: cardMouse.pressed
    readonly property var tokens: preset.tokens

    implicitHeight: 172
    radius: Theme.radiusMd
    color: active ? Theme.accentSoft : Theme.surfaceCardTranslucent
    border.width: 0
    scale: pressed ? 0.96 : (hovered ? 1.025 : 1.0)

    Behavior on scale {
        NumberAnimation {
            duration: root.pressed ? Theme.animFast : Theme.animNormal
            easing.type: root.pressed ? Easing.OutQuad : Easing.OutBack
            easing.overshoot: Theme.animSpringOvershoot
        }
    }

    // Hover surface tint via opacity to prevent transparent/alpha color flash
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: Theme.surfaceCardHover
        opacity: !root.active && root.hovered ? 0.9 : 0.0

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceMd
        spacing: Theme.spaceSm

        // Mini frame & surface preview
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 68
            radius: Theme.radiusSm
            color: root.tokens.frameBase
            border.width: 0
            clip: true

            // Simulated thicker top bar
            RowLayout {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: 5
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                height: 11

                Rectangle {
                    Layout.preferredWidth: root.active || root.hovered ? 32 : 26
                    Layout.preferredHeight: 5
                    radius: 2.5
                    color: root.tokens.accent

                    Behavior on Layout.preferredWidth { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 5
                    radius: 2.5
                    color: root.tokens.textMuted
                }

                Rectangle {
                    Layout.preferredWidth: 10
                    Layout.preferredHeight: 5
                    radius: 2.5
                    color: root.tokens.accentAlt
                }
            }

            // Inner cutout simulating the concave framed desktop window
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 20
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                anchors.bottomMargin: 5
                radius: 7
                color: root.tokens.windowBase
                border.width: 0

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 6

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.preferredWidth: 34
                        radius: 4
                        color: root.tokens.surfaceCard
                    }

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        radius: 4
                        color: root.tokens.surfaceElevated

                        Row {
                            anchors.centerIn: parent
                            spacing: root.hovered || root.active ? 6 : 4

                            Behavior on spacing { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }

                            Repeater {
                                model: root.preset.preview

                                delegate: Rectangle {
                                    required property string modelData
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: modelData
                                    border.width: 0
                                    scale: root.hovered || root.active ? 1.15 : 1.0

                                    Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Preset metadata
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceXs

            Rectangle {
                visible: root.active
                Layout.preferredWidth: 7
                Layout.preferredHeight: 7
                radius: 3.5
                color: Theme.accent
            }

            StyledText {
                text: root.preset.name
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: root.active ? Theme.accent : Theme.textPrimary
                Layout.fillWidth: true
            }

            Rectangle {
                radius: 4
                color: Theme.surfaceElevated
                border.width: 0
                implicitWidth: polText.implicitWidth + 10
                implicitHeight: 18

                StyledText {
                    id: polText
                    anchors.centerIn: parent
                    text: root.preset.polarity.toUpperCase()
                    mono: true
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    color: root.active ? Theme.accent : Theme.textMuted
                }
            }
        }

        StyledText {
            text: root.preset.tagline
            font.pixelSize: 12
            color: Theme.textSecondary
            maximumLineCount: 2
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }

    MouseArea {
        id: cardMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.selected(root.preset.id)
    }
}

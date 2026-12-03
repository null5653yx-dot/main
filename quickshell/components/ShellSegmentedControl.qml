pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core"

Rectangle {
    id: root

    property var options: [] // [{ id: string, label: string }]
    property string currentId: ""

    signal selected(string optionId)

    readonly property int innerPad: 4
    property bool _ready: false

    Component.onCompleted: Qt.callLater(() => root._ready = true)

    implicitWidth: segRow.implicitWidth + innerPad * 2
    implicitHeight: 38
    radius: height / 2
    color: Theme.surfaceInput
    border.width: 0

    readonly property int activeIndex: {
        for (let i = 0; i < options.length; i++) {
            if (options[i].id === currentId)
                return i;
        }
        return -1;
    }

    // Gliding pill highlight tracking the active segment
    Rectangle {
        id: activePill
        readonly property Item targetItem: root.activeIndex >= 0 && root.activeIndex < segRepeater.count
            ? segRepeater.itemAt(root.activeIndex) : null

        visible: targetItem !== null
        y: root.innerPad
        height: root.height - root.innerPad * 2
        x: targetItem ? targetItem.x + segRow.x : root.innerPad
        width: targetItem ? targetItem.width : 0
        radius: height / 2
        color: Theme.accentSoft

        Behavior on x {
            enabled: root._ready && Theme.animationsOn
            NumberAnimation {
                duration: Theme.animGlide
                easing.type: Easing.OutCubic
            }
        }
        Behavior on width {
            enabled: root._ready && Theme.animationsOn
            NumberAnimation {
                duration: Theme.animGlide
                easing.type: Easing.OutCubic
            }
        }
    }

    RowLayout {
        id: segRow
        anchors.fill: parent
        anchors.margins: root.innerPad
        spacing: 4

        Repeater {
            id: segRepeater
            model: root.options

            delegate: Rectangle {
                id: optBtn
                required property var modelData
                readonly property bool isActive: modelData.id === root.currentId

                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                implicitWidth: optTextMetric.implicitWidth + 20
                radius: height / 2
                color: Theme.withAlpha(Theme.surfaceCardHover, (!isActive && optMouse.containsMouse) ? 1.0 : 0.0)
                border.width: 0
                scale: optMouse.pressed ? 0.96 : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: optMouse.pressed ? Theme.animFast : Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                // Stable DemiBold metric prevents RowLayout from resizing segments mid-glide
                StyledText {
                    id: optTextMetric
                    visible: false
                    text: optBtn.modelData.label
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                StyledText {
                    id: optText
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    horizontalAlignment: Text.AlignHCenter
                    text: optBtn.modelData.label
                    font.pixelSize: 12
                    font.weight: optBtn.isActive ? Font.DemiBold : Font.Medium
                    color: optBtn.isActive ? Theme.accent : (optMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary)

                    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                }

                MouseArea {
                    id: optMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.selected(optBtn.modelData.id)
                }
            }
        }
    }
}

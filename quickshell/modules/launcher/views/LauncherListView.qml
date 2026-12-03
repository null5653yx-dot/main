pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../core"
import "../../../components"

ListView {
    id: root

    property var items: []
    property bool compactMode: false
    property bool showInlineActions: true
    property bool _ready: false

    signal itemActivated(var itemData)
    signal itemSelected(int idx)
    signal contextMenuRequested(var itemData, real sceneX, real sceneY)

    onVisibleChanged: {
        if (visible) {
            _ready = false;
            Qt.callLater(() => root._ready = true);
        } else {
            _ready = false;
        }
    }

    model: items
    clip: true
    spacing: compactMode ? 4 : 6
    boundsBehavior: Flickable.StopAtBounds
    highlightFollowsCurrentItem: false
    highlightMoveDuration: 0

    onCurrentIndexChanged: {
        if (currentIndex >= 0 && currentIndex < count)
            positionViewAtIndex(currentIndex, ListView.Contain);
    }

    highlight: Rectangle {
        visible: root.currentItem !== null
        x: 0
        y: root.currentItem ? root.currentItem.y : 0
        width: root.width
        height: root.currentItem ? root.currentItem.height : (root.compactMode ? 46 : 56)
        radius: Theme.radiusSm
        color: Theme.accentSoft

        Behavior on y {
            enabled: root._ready && Theme.animationsOn
            NumberAnimation {
                duration: Theme.animGlide
                easing.type: Easing.OutBack
                easing.overshoot: Theme.animGlideOvershoot
            }
        }
        Behavior on height {
            enabled: root._ready && Theme.animationsOn
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutCubic
            }
        }

        // Left active indicator bar (matches SidebarNav)
        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 5
            width: 3
            height: Math.min(22, parent.height - 18)
            radius: 1.5
            color: Theme.accent
        }
    }

    delegate: Rectangle {
        id: rowDelegate
        required property var modelData
        required property int index

        readonly property var app: modelData.app
        readonly property bool isSelected: ListView.isCurrentItem
        readonly property bool isHovered: rowHover.hovered
        readonly property bool hasSubActions: Config.launcher.showActions && app.actions && app.actions.length > 0

        HoverHandler { id: rowHover }

        width: root.width
        implicitHeight: root.compactMode ? 46 : Math.max(54, Config.launcher.iconSize + 20)
        height: implicitHeight
        radius: Theme.radiusSm
        color: Theme.withAlpha(Theme.surfaceCardHover, (!isSelected && isHovered) ? 1.0 : 0.0)
        border.width: 0
        scale: rowMouse.pressed ? 0.97 : 1.0

        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        Behavior on scale {
            NumberAnimation {
                duration: rowMouse.pressed ? Theme.animFast : Theme.animNormal
                easing.type: rowMouse.pressed ? Easing.OutQuad : Easing.OutBack
                easing.overshoot: Theme.animSpringOvershoot
            }
        }

        MouseArea {
            id: rowMouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                root.itemSelected(rowDelegate.index);
                if (mouse.button === Qt.RightButton) {
                    const pt = rowDelegate.mapToItem(null, mouse.x, mouse.y);
                    root.contextMenuRequested(rowDelegate.modelData, pt.x, pt.y);
                } else {
                    root.itemActivated(rowDelegate.modelData);
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: rowDelegate.isHovered && !rowDelegate.isSelected ? 17 : 14
            anchors.rightMargin: 12
            spacing: Theme.spaceMd

            Behavior on anchors.leftMargin {
                NumberAnimation {
                    duration: Theme.animNormal
                    easing.type: Easing.OutBack
                    easing.overshoot: Theme.animSpringOvershoot
                }
            }

            // App Icon
            Item {
                visible: Config.launcher.showIcons
                Layout.preferredWidth: root.compactMode ? Math.min(28, Config.launcher.iconSize) : Config.launcher.iconSize
                Layout.preferredHeight: Layout.preferredWidth
                Layout.alignment: Qt.AlignVCenter

                IconImage {
                    anchors.fill: parent
                    visible: rowDelegate.app.iconSource.length > 0
                    source: rowDelegate.app.iconSource
                    implicitSize: parent.width
                }

                Rectangle {
                    anchors.fill: parent
                    visible: rowDelegate.app.iconSource.length === 0
                    radius: Theme.radiusXs
                    color: Theme.surfaceElevated

                    StyledText {
                        anchors.centerIn: parent
                        text: rowDelegate.app.name.charAt(0).toUpperCase()
                        font.pixelSize: Math.round(parent.width * 0.48)
                        font.weight: Font.Bold
                        color: Theme.accent
                    }
                }
            }

            // Title & Description
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    StyledText {
                        text: rowDelegate.app.name
                        font.pixelSize: root.compactMode ? 13 : 14
                        font.weight: rowDelegate.isSelected ? Font.DemiBold : Font.Medium
                        color: Theme.textPrimary
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    // Terminal badge
                    Rectangle {
                        visible: rowDelegate.app.runInTerminal
                        implicitWidth: termLbl.implicitWidth + 10
                        implicitHeight: 18
                        radius: 4
                        color: Theme.surfaceElevated

                        StyledText {
                            id: termLbl
                            anchors.centerIn: parent
                            text: "tty"
                            mono: true
                            font.pixelSize: 10
                            color: Theme.textSecondary
                        }
                    }

                    // Pinned badge
                    StyledText {
                        visible: rowDelegate.modelData.pinned
                        text: "\uf08d"
                        mono: true
                        font.pixelSize: 11
                        color: Theme.accent
                    }
                }

                StyledText {
                    visible: Config.launcher.showDescriptions && rowDelegate.app.description.length > 0
                    text: rowDelegate.app.description
                    font.pixelSize: 11
                    color: rowDelegate.isSelected ? Theme.textSecondary : Theme.textMuted
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            // Inline sub-actions on selected/hovered row (when enabled)
            RowLayout {
                visible: root.showInlineActions && (rowDelegate.isSelected || rowDelegate.isHovered)
                spacing: 4
                Layout.alignment: Qt.AlignVCenter

                Repeater {
                    model: rowDelegate.hasSubActions ? rowDelegate.app.actions.slice(0, 2) : []

                    delegate: Rectangle {
                        id: quickAct
                        required property var modelData
                        implicitWidth: actTxt.implicitWidth + 14
                        implicitHeight: 24
                        radius: Theme.radiusXs
                        color: quickMouse.containsMouse ? Theme.accent : Theme.surfaceElevated

                        StyledText {
                            id: actTxt
                            anchors.centerIn: parent
                            text: quickAct.modelData.name
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            color: quickMouse.containsMouse ? Theme.textOnAccent : Theme.textSecondary
                        }

                        MouseArea {
                            id: quickMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: LauncherService.launchAction(rowDelegate.app, quickAct.modelData)
                        }
                    }
                }

                // More / Context menu button
                Rectangle {
                    implicitWidth: 24
                    implicitHeight: 24
                    radius: Theme.radiusXs
                    color: moreMouse.containsMouse ? Theme.surfaceElevated : Theme.withAlpha(Theme.surfaceElevated, 0.0)
                    scale: moreMouse.pressed ? 0.90 : (moreMouse.containsMouse ? 1.08 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    Behavior on scale {
                        NumberAnimation {
                            duration: moreMouse.pressed ? Theme.animFast : Theme.animNormal
                            easing.type: moreMouse.pressed ? Easing.OutQuad : Easing.OutBack
                            easing.overshoot: Theme.animSpringOvershoot
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: "\uf142"
                        mono: true
                        font.pixelSize: 12
                        color: moreMouse.containsMouse ? Theme.textPrimary : Theme.textMuted
                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }

                    MouseArea {
                        id: moreMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.itemSelected(rowDelegate.index);
                            const pt = parent.mapToItem(null, 0, parent.height + 4);
                            root.contextMenuRequested(rowDelegate.modelData, pt.x, pt.y);
                        }
                    }
                }
            }
        }
    }
}

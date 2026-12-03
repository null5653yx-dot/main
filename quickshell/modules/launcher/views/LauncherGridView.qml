pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../../core"
import "../../../components"

GridView {
    id: root

    property var items: []
    property int columns: 5
    property bool spacious: false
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

    readonly property int safeColumns: Math.max(2, columns)
    readonly property int actualColumns: cellWidth > 0 ? Math.max(1, Math.floor(width / cellWidth)) : safeColumns
    readonly property int tileIconSize: spacious
        ? Math.max(48, Math.round(Config.launcher.iconSize * 1.4))
        : Config.launcher.iconSize

    model: items
    clip: true
    cellWidth: Math.max(88, Math.floor(width / safeColumns))
    cellHeight: tileIconSize + (spacious ? 58 : 48)
    boundsBehavior: Flickable.StopAtBounds
    highlightFollowsCurrentItem: false
    highlightMoveDuration: 0

    onCurrentIndexChanged: {
        if (currentIndex >= 0 && currentIndex < count)
            positionViewAtIndex(currentIndex, GridView.Contain);
    }

    highlight: Item {
        visible: root.currentItem !== null
        x: root.currentItem ? root.currentItem.x : 0
        y: root.currentItem ? root.currentItem.y : 0
        width: root.cellWidth
        height: root.cellHeight

        Behavior on x {
            enabled: root._ready && Theme.animationsOn
            NumberAnimation {
                duration: Theme.animGlide
                easing.type: Easing.OutBack
                easing.overshoot: Theme.animGlideOvershoot
            }
        }
        Behavior on y {
            enabled: root._ready && Theme.animationsOn
            NumberAnimation {
                duration: Theme.animGlide
                easing.type: Easing.OutBack
                easing.overshoot: Theme.animGlideOvershoot
            }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: root.spacious ? 6 : 4
            radius: Theme.radiusMd
            color: Theme.accentSoft
        }
    }

    delegate: Item {
        id: tileWrap
        required property var modelData
        required property int index

        readonly property var app: modelData.app
        readonly property bool isSelected: GridView.isCurrentItem
        readonly property bool isHovered: tileHover.hovered

        width: root.cellWidth
        height: root.cellHeight

        Rectangle {
            id: tileCard
            anchors.fill: parent
            anchors.margins: root.spacious ? 6 : 4
            radius: Theme.radiusMd
            color: "transparent"
            border.width: 0
            scale: tileMouse.pressed ? 0.95 : (tileWrap.isHovered ? 1.03 : 1.0)

            HoverHandler { id: tileHover }

            Behavior on scale {
                NumberAnimation {
                    duration: tileMouse.pressed ? Theme.animFast : Theme.animNormal
                    easing.type: tileMouse.pressed ? Easing.OutQuad : Easing.OutBack
                    easing.overshoot: Theme.animSpringOvershoot
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.withAlpha(Theme.textPrimary, 0.04)
                opacity: tileWrap.isSelected ? 0.0 : 1.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.surfaceCardHover
                opacity: (!tileWrap.isSelected && tileWrap.isHovered) ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
            }

            // Pinned corner dot/glyph
            StyledText {
                visible: tileWrap.modelData.pinned
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 7
                anchors.rightMargin: 8
                text: "\uf08d"
                mono: true
                font.pixelSize: 10
                color: Theme.accent
            }

            // Sub-actions indicator dot when hovered/selected
            Rectangle {
                visible: Config.launcher.showActions && tileWrap.app.actions && tileWrap.app.actions.length > 0 && (tileWrap.isSelected || tileWrap.isHovered)
                z: 2
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: 6
                anchors.leftMargin: 6
                width: 20
                height: 20
                radius: Theme.radiusXs
                color: actBtnMouse.containsMouse ? Theme.accent : Theme.surfaceElevated

                StyledText {
                    anchors.centerIn: parent
                    text: "\uf142"
                    mono: true
                    font.pixelSize: 10
                    color: actBtnMouse.containsMouse ? Theme.textOnAccent : Theme.textSecondary
                }

                MouseArea {
                    id: actBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.itemSelected(tileWrap.index);
                        const pt = parent.mapToItem(null, 0, parent.height + 4);
                        root.contextMenuRequested(tileWrap.modelData, pt.x, pt.y);
                    }
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                width: parent.width - 14
                spacing: 8

                Item {
                    visible: Config.launcher.showIcons
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: root.tileIconSize
                    Layout.preferredHeight: root.tileIconSize

                    IconImage {
                        anchors.fill: parent
                        visible: tileWrap.app.iconSource.length > 0
                        source: tileWrap.app.iconSource
                        implicitSize: parent.width
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: tileWrap.app.iconSource.length === 0
                        radius: Theme.radiusSm
                        color: Theme.surfaceElevated

                        StyledText {
                            anchors.centerIn: parent
                            text: tileWrap.app.name.charAt(0).toUpperCase()
                            font.pixelSize: Math.round(parent.width * 0.45)
                            font.weight: Font.Bold
                            color: Theme.accent
                        }
                    }
                }

                StyledText {
                    text: tileWrap.app.name
                    font.pixelSize: root.spacious ? 13 : 12
                    font.weight: tileWrap.isSelected ? Font.DemiBold : Font.Medium
                    color: tileWrap.isSelected ? Theme.textPrimary : Theme.textSecondary
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    Layout.fillWidth: true
                }
            }

            MouseArea {
                id: tileMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    root.itemSelected(tileWrap.index);
                    if (mouse.button === Qt.RightButton) {
                        const pt = tileCard.mapToItem(null, mouse.x, mouse.y);
                        root.contextMenuRequested(tileWrap.modelData, pt.x, pt.y);
                    } else {
                        root.itemActivated(tileWrap.modelData);
                    }
                }
            }
        }
    }
}

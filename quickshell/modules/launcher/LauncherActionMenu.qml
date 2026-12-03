pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../core"
import "../../components"

Item {
    id: root

    property var itemData: null
    property bool open: false
    property int selectedIndex: 0
    property bool _ready: false
    signal closeRequested()

    readonly property var app: itemData ? itemData.app : null
    readonly property var actionsList: (Config.launcher.showActions && app && app.actions) ? app.actions : []
    readonly property bool isPinned: itemData ? Boolean(itemData.pinned) : false
    readonly property int itemCount: 1 + actionsList.length
    readonly property int estimatedHeight: 12 + Theme.borderWidth * 2 + 32 + (actionsList.length > 0 ? 5 + actionsList.length * 34 : 0)

    onOpenChanged: {
        if (open) {
            selectedIndex = 0;
            _ready = false;
            Qt.callLater(() => root._ready = true);
        } else {
            _ready = false;
        }
    }

    function moveSelection(delta: int): void {
        if (itemCount <= 0)
            return;
        selectedIndex = Math.max(0, Math.min(itemCount - 1, selectedIndex + delta));
    }

    function activateSelected(): void {
        if (!app)
            return;
        if (selectedIndex === 0) {
            LauncherService.togglePin(app.id);
            closeRequested();
            return;
        }
        const actIdx = selectedIndex - 1;
        if (actIdx >= 0 && actIdx < actionsList.length) {
            LauncherService.launchAction(app, actionsList[actIdx]);
            closeRequested();
        }
    }

    visible: open && app !== null
    implicitWidth: menuCard.implicitWidth
    implicitHeight: menuCard.implicitHeight

    Rectangle {
        id: menuCard
        implicitWidth: 230 + Theme.borderWidth * 2
        implicitHeight: menuCol.implicitHeight + 12 + Theme.borderWidth * 2
        radius: Theme.radiusMd
        color: Theme.surfaceElevated
        border.width: Theme.borderWidth
        border.color: Theme.withAlpha(Theme.accent, 0.6)

        // Gliding highlight pill
        Rectangle {
            id: menuHighlight
            readonly property Item targetRow: {
                if (root.selectedIndex === 0)
                    return pinRow;
                const actIdx = root.selectedIndex - 1;
                if (actIdx >= 0 && actIdx < actRepeater.count)
                    return actRepeater.itemAt(actIdx);
                return null;
            }

            visible: targetRow !== null
            x: menuCol.x
            y: targetRow ? (menuCol.y + targetRow.y) : menuCol.y
            width: menuCol.width
            height: targetRow ? targetRow.height : 32
            radius: Theme.radiusXs
            color: Theme.accentSoft

            Behavior on y {
                enabled: root._ready && Theme.animationsOn
                NumberAnimation {
                    duration: Theme.animGlide
                    easing.type: Easing.OutBack
                    easing.overshoot: Theme.animGlideOvershoot
                }
            }
        }

        ColumnLayout {
            id: menuCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 6 + Theme.borderWidth
            spacing: 2

            // Pin / Unpin entry
            Rectangle {
                id: pinRow
                readonly property bool isSel: root.selectedIndex === 0
                Layout.fillWidth: true
                implicitHeight: 32
                radius: Theme.radiusXs
                color: Theme.withAlpha(Theme.surfaceCardHover, (!isSel && pinMouse.containsMouse) ? 1.0 : 0.0)

                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    StyledText {
                        text: "\uf08d"
                        mono: true
                        font.pixelSize: 12
                        color: root.isPinned || pinRow.isSel ? Theme.accent : Theme.textSecondary
                    }

                    StyledText {
                        text: root.isPinned ? "Unpin from Favorites" : "Pin to Favorites"
                        font.pixelSize: 12
                        font.weight: pinRow.isSel ? Font.DemiBold : Font.Medium
                        color: Theme.textPrimary
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    id: pinMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.selectedIndex = 0
                    onClicked: {
                        if (root.app)
                            LauncherService.togglePin(root.app.id);
                        root.closeRequested();
                    }
                }
            }

            Rectangle {
                visible: root.actionsList.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                implicitHeight: 1
                color: Theme.withAlpha(Theme.borderSubtle, 0.7)
            }

            Repeater {
                id: actRepeater
                model: root.actionsList

                delegate: Rectangle {
                    id: actRow
                    required property var modelData
                    required property int index
                    readonly property bool isSel: root.selectedIndex === (index + 1)

                    Layout.fillWidth: true
                    implicitHeight: 32
                    radius: Theme.radiusXs
                    color: Theme.withAlpha(Theme.surfaceCardHover, (!isSel && actMouse.containsMouse) ? 1.0 : 0.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        IconImage {
                            visible: actRow.modelData.iconSource && actRow.modelData.iconSource.length > 0
                            source: actRow.modelData.iconSource || ""
                            implicitSize: 14
                            Layout.alignment: Qt.AlignVCenter
                        }

                        StyledText {
                            visible: !actRow.modelData.iconSource || actRow.modelData.iconSource.length === 0
                            text: "\uf04b"
                            mono: true
                            font.pixelSize: 10
                            color: actRow.isSel || actMouse.containsMouse ? Theme.accent : Theme.textSecondary
                        }

                        StyledText {
                            text: actRow.modelData.name
                            font.pixelSize: 12
                            font.weight: actRow.isSel ? Font.DemiBold : Font.Medium
                            color: actRow.isSel || actMouse.containsMouse ? Theme.accent : Theme.textPrimary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: actMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selectedIndex = actRow.index + 1
                        onClicked: {
                            LauncherService.launchAction(root.app, actRow.modelData);
                            root.closeRequested();
                        }
                    }
                }
            }
        }
    }
}

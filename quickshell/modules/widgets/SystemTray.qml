pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray as Tray
import Quickshell.Widgets
import "../../core"

Item {
    id: root

    readonly property var cfg: Config.systemTray

    readonly property bool hasVisibleItems: {
        const list = Tray.SystemTray.items ? Tray.SystemTray.items.values : [];
        for (let i = 0; i < list.length; i++) {
            const item = list[i];
            if (item && (cfg.showPassive || item.status !== Tray.Status.Passive))
                return true;
        }
        return false;
    }

    visible: cfg.enabled && hasVisibleItems
    implicitWidth: visible ? pill.implicitWidth : 0
    implicitHeight: pill.implicitHeight

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: row.implicitWidth + (root.cfg.showContainer ? 16 + Theme.borderWidth * 2 : 6)
        implicitHeight: Math.max(28, root.cfg.iconSize + 12) + (root.cfg.showContainer ? Theme.borderWidth * 2 : 0)
        radius: height / 2
        border.width: root.cfg.showContainer ? Theme.borderWidth : 0
        border.color: Theme.withAlpha(Theme.borderSubtle, 0.7)
        color: root.cfg.showContainer
            ? Theme.withAlpha(Theme.surfaceElevated, 0.55)
            : Theme.withAlpha(Theme.surfaceElevated, 0.0)

        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: root.cfg.spacing

            Repeater {
                model: Tray.SystemTray.items

                delegate: Item {
                    id: trayItem
                    required property Tray.SystemTrayItem modelData

                    readonly property bool itemShown: modelData ? (root.cfg.showPassive || modelData.status !== Tray.Status.Passive) : false
                    readonly property bool needsAttention: modelData ? modelData.status === Tray.Status.NeedsAttention : false
                    readonly property int slotSize: Math.max(20, root.cfg.iconSize + 6)

                    visible: itemShown
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: slotSize
                    implicitHeight: slotSize

                    scale: itemMouse.pressed ? 0.88 : (itemMouse.containsMouse ? 1.12 : 1.0)

                    Behavior on scale {
                        NumberAnimation {
                            duration: itemMouse.pressed ? Theme.animFast : Theme.animNormal
                            easing.type: itemMouse.pressed ? Easing.OutQuad : Easing.OutBack
                            easing.overshoot: Theme.animSpringOvershoot
                        }
                    }

                    function openMenu(): void {
                        const win = trayItem.QsWindow.window;
                        if (!win || !modelData || !modelData.hasMenu)
                            return;
                        const pt = trayItem.mapToItem(null, 0, trayItem.height + 6);
                        modelData.display(win, Math.round(pt.x), Math.round(pt.y));
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusXs
                        color: Theme.withAlpha(Theme.textPrimary, itemMouse.containsMouse ? 0.10 : 0.0)

                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }

                    IconImage {
                        anchors.centerIn: parent
                        source: trayItem.modelData ? trayItem.modelData.icon : ""
                        implicitSize: root.cfg.iconSize
                    }

                    Rectangle {
                        visible: trayItem.needsAttention
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 2
                        anchors.rightMargin: 2
                        width: 5
                        height: 5
                        radius: 2.5
                        color: Theme.accent
                    }

                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ev => {
                            if (ev.button === Qt.LeftButton) {
                                if (trayItem.modelData.onlyMenu)
                                    trayItem.openMenu();
                                else
                                    trayItem.modelData.activate();
                            } else if (ev.button === Qt.MiddleButton) {
                                trayItem.modelData.secondaryActivate();
                            } else if (ev.button === Qt.RightButton) {
                                if (trayItem.modelData.hasMenu)
                                    trayItem.openMenu();
                                else
                                    ShellState.openSettings("systemTray");
                            }
                        }
                        onWheel: wheel => {
                            const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                            if (delta !== 0) {
                                trayItem.modelData.scroll(delta, wheel.angleDelta.y === 0);
                                wheel.accepted = true;
                            }
                        }
                    }
                }
            }
        }
    }
}

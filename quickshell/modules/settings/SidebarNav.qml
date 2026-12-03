pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../core"
import "../../components"

Rectangle {
    id: root

    property string currentPage: "themes"
    property bool _ready: false
    signal pageSelected(string pageId)

    Component.onCompleted: Qt.callLater(() => root._ready = true)
    onVisibleChanged: {
        if (visible)
            Qt.callLater(navScroller.ensureActiveVisible);
    }

    readonly property var navItems: [
        { id: "themes", glyph: "\uf1fc", label: "Themes" },
        { id: "appearance", glyph: "\uf042", label: "Appearance" },
        { id: "dashboard", glyph: "\uf0e4", label: "Dashboard" },
        { id: "launcher", glyph: "\uf135", label: "App Launcher" },
        { id: "frame", glyph: "\uf2d0", label: "Frame" },
        { id: "workspaces", glyph: "\uf009", label: "Workspaces" },
        { id: "activeWindow", glyph: "\uf2d2", label: "Active Window" },
        { id: "volume", glyph: "\uf028", label: "Volume" },
        { id: "brightness", glyph: "\uf185", label: "Brightness" },
        { id: "battery", glyph: "\uf240", label: "Battery" },
        { id: "osd", glyph: "\uf1de", label: "OSD" },
        { id: "mako", glyph: "\uf0f3", label: "Notifications" },
        { id: "systemTray", glyph: "\uf141", label: "System Tray" },
        { id: "clock", glyph: "\uf017", label: "Clock" }
    ]

    readonly property int activeIndex: {
        for (let i = 0; i < navItems.length; i++) {
            if (navItems[i].id === currentPage)
                return i;
        }
        return 0;
    }

    implicitWidth: 196
    color: Theme.withAlpha(Theme.frameBase, Math.min(1.0, Config.appearance.windowOpacity + 0.03))
    border.width: 0

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceLg
        spacing: Theme.spaceLg

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            Rectangle {
                Layout.preferredWidth: 8
                Layout.preferredHeight: 8
                radius: 4
                color: Theme.accent
            }

            StyledText {
                text: "Settings"
                font.pixelSize: 16
                font.weight: Font.Bold
                color: Theme.textPrimary
                Layout.fillWidth: true
            }
        }

        ScrollView {
            id: navScroller
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth

            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff

            function ensureActiveVisible() {
                const flick = contentItem as Flickable;
                const item = activeHighlight.targetItem;
                if (!flick || !item || navScroller.height <= 0) return;
                const top = item.y;
                const bottom = item.y + item.height;
                const viewTop = flick.contentY;
                const viewBottom = viewTop + navScroller.height;
                const maxY = Math.max(0, flick.contentHeight - navScroller.height);
                if (top < viewTop) {
                    flick.contentY = Math.max(0, top);
                } else if (bottom > viewBottom) {
                    flick.contentY = Math.min(maxY, bottom - navScroller.height);
                }
            }

            Connections {
                target: root
                function onActiveIndexChanged() { Qt.callLater(navScroller.ensureActiveVisible); }
            }

            Item {
                width: navScroller.availableWidth
                implicitHeight: navColumn.implicitHeight

                // Gliding active selection pill
                Rectangle {
                    id: activeHighlight
                    readonly property Item targetItem: root.activeIndex >= 0 && root.activeIndex < navRepeater.count
                        ? navRepeater.itemAt(root.activeIndex) : null

                    visible: targetItem !== null
                    x: 0
                    y: targetItem ? targetItem.y : 0
                    width: navColumn.width
                    height: targetItem ? targetItem.height : 38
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

                    Rectangle {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 5
                        width: 3
                        height: 18
                        radius: 1.5
                        color: Theme.accent
                    }
                }

                ColumnLayout {
                    id: navColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: 4

                    Repeater {
                        id: navRepeater
                        model: root.navItems

                        delegate: Rectangle {
                            id: navItem
                            required property var modelData
                            readonly property bool active: modelData.id === root.currentPage
                            readonly property bool hovered: navMouse.containsMouse
                            readonly property bool pressed: navMouse.pressed

                            Layout.fillWidth: true
                            implicitHeight: 38
                            radius: Theme.radiusSm
                            color: Theme.withAlpha(Theme.surfaceCardHover, (!active && hovered) ? 1.0 : 0.0)
                            border.width: 0
                            scale: pressed ? 0.96 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: navItem.pressed ? Theme.animFast : Theme.animNormal
                                    easing.type: navItem.pressed ? Easing.OutQuad : Easing.OutBack
                                    easing.overshoot: Theme.animSpringOvershoot
                                }
                            }
                            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: navItem.hovered && !navItem.active ? 17 : 14
                                anchors.rightMargin: 12
                                spacing: Theme.spaceMd

                                Behavior on anchors.leftMargin {
                                    NumberAnimation {
                                        duration: Theme.animNormal
                                        easing.type: Easing.OutBack
                                        easing.overshoot: Theme.animSpringOvershoot
                                    }
                                }

                                StyledText {
                                    text: navItem.modelData.glyph
                                    mono: true
                                    font.pixelSize: 14
                                    color: navItem.active ? Theme.accent : (navItem.hovered ? Theme.textPrimary : Theme.textSecondary)
                                    scale: navItem.hovered ? 1.1 : 1.0

                                    Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }
                                    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                                }

                                StyledText {
                                    text: navItem.modelData.label
                                    font.pixelSize: 13
                                    font.weight: navItem.active ? Font.DemiBold : Font.Medium
                                    color: navItem.active ? Theme.textPrimary : (navItem.hovered ? Theme.textPrimary : Theme.textSecondary)
                                    Layout.fillWidth: true
                                }
                            }

                            MouseArea {
                                id: navMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.pageSelected(navItem.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }
}

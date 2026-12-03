pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "../../core"
import "../../components"
import "widgets"

Scope {
    id: root

    Connections {
        target: ShellState
        function onDashboardOpenChanged(): void {
            win.visible = ShellState.dashboardOpen;
            if (ShellState.dashboardOpen)
                openAnim.restart();
        }
    }

    FloatingWindow {
        id: win

        title: "Shell Dashboard"
        visible: false
        color: "transparent"
        implicitWidth: 920
        implicitHeight: 740
        minimumSize: Qt.size(720, 480)

        Component.onCompleted: visible = ShellState.dashboardOpen
        onVisibleChanged: {
            if (!visible && ShellState.dashboardOpen)
                ShellState.closeDashboard();
        }

        Region { id: emptyBlur }
        Region { id: fullBlur; item: windowSurface }
        BackgroundEffect.blurRegion: Config.appearance.blurEnabled ? fullBlur : emptyBlur

        Rectangle {
            id: windowSurface
            anchors.fill: parent
            visible: win.visible
            radius: 0
            color: Theme.surfaceWindow
            border.width: 0
            clip: true
            focus: true

            NumberAnimation {
                id: openAnim
                target: windowSurface
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: Theme.animFast
                easing.type: Easing.OutQuad
            }

            Shortcut {
                sequence: "Escape"
                enabled: win.visible
                onActivated: ShellState.closeDashboard()
            }

            AsciiBackdrop {
                anchors.fill: parent
                active: win.visible
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // Top drag strip
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 16

                    DragHandler {
                        onActiveChanged: {
                            if (active)
                                win.startSystemMove();
                        }
                    }
                }

                // Scrollable canvas for dashboard widgets
                ScrollView {
                    id: scroller
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentWidth: availableWidth

                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                    ScrollBar.vertical.policy: ScrollBar.AlwaysOff

                    Item {
                        width: scroller.availableWidth
                        implicitHeight: contentColumn.implicitHeight + Theme.spaceSm + Theme.spaceXl

                        ColumnLayout {
                            id: contentColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.leftMargin: Theme.spaceXl
                            anchors.rightMargin: Theme.spaceXl
                            anchors.topMargin: Theme.spaceSm
                            spacing: Theme.spaceLg

                            HeroRow {}

                            RowLayout {
                                visible: Config.dashboard.showAudioCard || Config.dashboard.showBrightnessCard || Config.dashboard.showMediaCard
                                Layout.fillWidth: true
                                spacing: Theme.spaceLg

                                ControlsRow {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    Layout.minimumWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                }

                                MediaCard {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    Layout.minimumWidth: 0
                                    Layout.fillHeight: true
                                }

                                Item {
                                    visible: !Config.dashboard.showMediaCard
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    Layout.minimumWidth: 0
                                }
                            }

                            RowLayout {
                                visible: Config.dashboard.showCalendarCard || Config.dashboard.showSystemCard
                                Layout.fillWidth: true
                                spacing: Theme.spaceLg

                                CalendarCard {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 6
                                    Layout.minimumWidth: 0
                                }

                                SystemMonitorCard {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 4
                                    Layout.minimumWidth: 0
                                    Layout.fillHeight: true
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

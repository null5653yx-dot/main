pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "../../core"
import "../../components"
import "pages"

Scope {
    id: root

    Connections {
        target: ShellState
        function onSettingsOpenChanged(): void {
            win.visible = ShellState.settingsOpen;
            if (ShellState.settingsOpen)
                openAnim.restart();
        }
        function onSettingsPageChanged(): void {
            const flick = scroller.contentItem as Flickable;
            if (flick)
                flick.contentY = 0;
        }
    }

    FloatingWindow {
        id: win

        title: "Shell Settings"
        visible: false
        color: "transparent"
        implicitWidth: 880
        implicitHeight: 600
        minimumSize: Qt.size(720, 480)

        Component.onCompleted: visible = ShellState.settingsOpen
        onVisibleChanged: {
            if (!visible && ShellState.settingsOpen)
                ShellState.closeSettings();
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
                onActivated: ShellState.closeSettings()
            }

            RowLayout {
                anchors.fill: parent
                spacing: 0

                SidebarNav {
                    Layout.fillHeight: true
                    currentPage: ShellState.settingsPage
                    onPageSelected: pageId => ShellState.settingsPage = pageId
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 0

                    // Top drag bar
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 28

                        DragHandler {
                            onActiveChanged: {
                                if (active)
                                    win.startSystemMove();
                            }
                        }
                    }

                    // Scrollable page content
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
                            implicitHeight: pageLoader.implicitHeight + Theme.spaceXl * 2

                            Loader {
                                id: pageLoader
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: Theme.spaceXl

                                property real _slideOffset: 0
                                transform: Translate { y: pageLoader._slideOffset }

                                ParallelAnimation {
                                    id: pageEnterAnim
                                    NumberAnimation { target: pageLoader; property: "opacity"; from: 0.0; to: 1.0; duration: Theme.animNormal; easing.type: Easing.OutQuad }
                                    NumberAnimation { target: pageLoader; property: "_slideOffset"; from: 10; to: 0; duration: Theme.animGlide; easing.type: Easing.OutCubic }
                                }

                                onLoaded: pageEnterAnim.restart()

                                sourceComponent: {
                                    switch (ShellState.settingsPage) {
                                    case "appearance":
                                        return appearancePageComp;
                                    case "dashboard":
                                        return dashboardPageComp;
                                    case "launcher":
                                        return launcherPageComp;
                                    case "frame":
                                        return framePageComp;
                                    case "workspaces":
                                        return workspacesPageComp;
                                    case "activeWindow":
                                        return activeWindowPageComp;
                                    case "volume":
                                        return volumePageComp;
                                    case "brightness":
                                        return brightnessPageComp;
                                    case "battery":
                                        return batteryPageComp;
                                    case "osd":
                                        return osdPageComp;
                                    case "mako":
                                        return makoPageComp;
                                    case "systemTray":
                                        return systemTrayPageComp;
                                    case "clock":
                                        return clockPageComp;
                                    case "themes":
                                    default:
                                        return themePageComp;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: themePageComp
        ThemePage {}
    }

    Component {
        id: appearancePageComp
        AppearancePage {}
    }

    Component {
        id: dashboardPageComp
        DashboardPage {}
    }

    Component {
        id: launcherPageComp
        LauncherPage {}
    }

    Component {
        id: framePageComp
        FramePage {}
    }

    Component {
        id: workspacesPageComp
        WorkspacesPage {}
    }

    Component {
        id: clockPageComp
        ClockPage {}
    }

    Component {
        id: activeWindowPageComp
        ActiveWindowPage {}
    }

    Component {
        id: volumePageComp
        VolumePage {}
    }

    Component {
        id: brightnessPageComp
        BrightnessPage {}
    }

    Component {
        id: batteryPageComp
        BatteryPage {}
    }

    Component {
        id: osdPageComp
        OsdPage {}
    }

    Component {
        id: makoPageComp
        MakoPage {}
    }

    Component {
        id: systemTrayPageComp
        SystemTrayPage {}
    }
}

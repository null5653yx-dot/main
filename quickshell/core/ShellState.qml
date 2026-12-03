pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool settingsOpen: false
    property string settingsPage: "themes"
    property bool dashboardOpen: false
    property bool launcherOpen: false

    signal osdRequested(string kind)

    readonly property var validSettingsPages: [
        "themes", "appearance", "dashboard", "launcher", "frame",
        "workspaces", "activeWindow", "volume", "brightness", "battery",
        "osd", "mako", "systemTray", "clock"
    ]

    function toggleSettings(): void {
        settingsOpen = !settingsOpen;
    }

    function openSettings(page: string): void {
        if (page && page.length > 0)
            settingsPage = validSettingsPages.indexOf(page) !== -1 ? page : "themes";
        settingsOpen = true;
    }

    function closeSettings(): void {
        settingsOpen = false;
    }

    function toggleDashboard(): void {
        dashboardOpen = !dashboardOpen;
    }

    function openDashboard(): void {
        dashboardOpen = true;
    }

    function closeDashboard(): void {
        dashboardOpen = false;
    }

    function toggleLauncher(): void {
        launcherOpen = !launcherOpen;
    }

    function openLauncher(): void {
        launcherOpen = true;
    }

    function closeLauncher(): void {
        launcherOpen = false;
    }

    function showOsd(kind: string): void {
        osdRequested(kind);
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import "../../core"
import "../../components"

TopBarPill {
    id: root

    readonly property var cfg: Config.activeWindow
    readonly property var toplevel: Hyprland.activeToplevel
    readonly property bool hasWindow: toplevel !== null

    readonly property string rawTitle: toplevel && toplevel.title ? toplevel.title : ""
    readonly property string rawClass: {
        if (!toplevel) return "";
        if (toplevel.lastIpcObject && toplevel.lastIpcObject.class)
            return String(toplevel.lastIpcObject.class);
        if (toplevel.wayland && toplevel.wayland.appId)
            return String(toplevel.wayland.appId);
        return "";
    }

    readonly property var desktopEntry: rawClass.length > 0 ? DesktopEntries.heuristicLookup(rawClass) : null
    readonly property string appName: desktopEntry && desktopEntry.name ? desktopEntry.name : rawClass
    readonly property string iconSource: {
        if (!root.cfg.showIcon || !hasWindow)
            return "";
        if (desktopEntry && desktopEntry.icon) {
            const resolved = Quickshell.iconPath(desktopEntry.icon, true);
            if (resolved.length > 0)
                return resolved;
        }
        if (rawClass.length > 0)
            return Quickshell.iconPath(rawClass.toLowerCase(), true);
        return "";
    }

    readonly property string displayText: {
        if (!hasWindow)
            return "Desktop";
        if (cfg.displayMode === "app")
            return appName.length > 0 ? appName : (rawTitle.length > 0 ? rawTitle : "Window");
        if (cfg.displayMode === "both") {
            if (appName.length > 0 && rawTitle.length > 0 && appName !== rawTitle)
                return `${appName} — ${rawTitle}`;
            return rawTitle.length > 0 ? rawTitle : appName;
        }
        return rawTitle.length > 0 ? rawTitle : (appName.length > 0 ? appName : "Window");
    }

    readonly property bool shown: hasWindow || !cfg.hideWhenEmpty

    visible: opacity > 0.01
    opacity: shown ? 1.0 : 0.0
    showContainer: cfg.showContainer
    fontSize: cfg.fontSize
    maxWidth: cfg.maxWidth
    horizontalPad: cfg.showContainer ? 22 : 8
    contentSpacing: 7
    interactive: false
    clampToWidth: true
    acceptedButtons: Qt.RightButton

    Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

    onClicked: ev => {
        if (ev.button === Qt.RightButton)
            ShellState.openSettings("activeWindow");
    }

    IconImage {
        visible: root.cfg.showIcon && root.iconSource.length > 0
        source: root.iconSource
        implicitSize: Math.max(14, root.cfg.fontSize + 2)
        Layout.alignment: Qt.AlignVCenter
    }

    StyledText {
        text: root.displayText
        mono: root.cfg.useMonoFont
        font.pixelSize: root.cfg.fontSize
        font.weight: Font.Medium
        color: root.hasWindow ? Theme.textPrimary : Theme.textMuted
        elide: Text.ElideRight
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
    }
}

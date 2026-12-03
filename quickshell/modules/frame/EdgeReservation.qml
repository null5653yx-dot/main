pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../core"

Scope {
    id: root

    readonly property var targetScreen: HyprlandBridge.primaryScreen
    readonly property int topH: Config.effectiveFrameTop
    readonly property int sideW: Config.effectiveFrameSide
    readonly property int bottomH: Config.effectiveFrameBottom

    component EdgeSpacer: PanelWindow {
        screen: root.targetScreen
        exclusionMode: ExclusionMode.Normal
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "quickshell-spacer"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}
        HyprlandWindow.visibleMask: Region {}
    }

    EdgeSpacer {
        anchors { top: true; left: true; right: true }
        implicitHeight: root.topH
        exclusiveZone: root.topH
    }

    EdgeSpacer {
        anchors { bottom: true; left: true; right: true }
        implicitHeight: root.bottomH
        exclusiveZone: root.bottomH
    }

    EdgeSpacer {
        anchors { left: true; top: true; bottom: true }
        implicitWidth: root.sideW
        exclusiveZone: root.sideW
    }

    EdgeSpacer {
        anchors { right: true; top: true; bottom: true }
        implicitWidth: root.sideW
        exclusiveZone: root.sideW
    }
}

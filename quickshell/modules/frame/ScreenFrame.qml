pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../core"
import "../../core/FrameMath.js" as FrameMath

Scope {
    id: root

    readonly property var targetScreen: HyprlandBridge.primaryScreen

    // Reserve Hyprland exclusive tiling zones on all four edges
    EdgeReservation {}

    PanelWindow {
        id: frameWindow

        screen: root.targetScreen
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-frame"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property real topH: Config.effectiveFrameTop
        readonly property real leftW: Config.effectiveFrameSide
        readonly property real rightW: Config.effectiveFrameSide
        readonly property real bottomH: Config.effectiveFrameBottom

        readonly property real innerX: leftW
        readonly property real innerY: topH
        readonly property real innerW: Math.max(1, width - leftW - rightW)
        readonly property real innerH: Math.max(1, height - topH - bottomH)
        readonly property real filletR: Math.max(0, Math.min(Config.frame.filletRadius, innerW / 2, innerH / 2))

        readonly property string innerContourPath: FrameMath.innerRoundedRectSvg(
            innerX, innerY, innerW, innerH, filletR
        )

        readonly property string outerFramePath: FrameMath.frameRingSvg(
            Math.max(1, width), Math.max(1, height), innerX, innerY, innerW, innerH, filletR
        )

        FrameRegion {
            id: frameRegion
            frameWidth: frameWindow.width
            frameHeight: frameWindow.height
            innerX: frameWindow.innerX
            innerY: frameWindow.innerY
            innerWidth: frameWindow.innerW
            innerHeight: frameWindow.innerH
            filletRadius: frameWindow.filletR
        }

        // Exact frame ring for pointer pass-through (center cutout is click-through)
        mask: frameRegion

        // Compositor damage/visibility optimization for the hollow center
        HyprlandWindow.visibleMask: frameRegion

        // Wayland ext-background-effect-v1 blur mask matching the exact frame & concave corners
        Region {
            id: emptyBlurRegion
        }

        BackgroundEffect.blurRegion: Config.appearance.blurEnabled ? frameRegion : emptyBlurRegion

        // Single-piece unified 4-bar frame with smooth concave inner corner fillets
        Shape {
            id: frameShape
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            antialiasing: true

            // Fill: outer full-screen rect minus inner rounded rect
            ShapePath {
                fillColor: Theme.surfaceFrame
                strokeColor: "transparent"
                strokeWidth: -1
                fillRule: ShapePath.OddEvenFill

                PathSvg { path: frameWindow.outerFramePath }
            }

            // Crisp continuous inner hairline along the 4 edges + concave fillets
            ShapePath {
                fillColor: "transparent"
                strokeColor: Theme.frameInnerBorderColor
                strokeWidth: Config.appearance.innerBorderEnabled ? Theme.borderWidth : -1
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg { path: frameWindow.innerContourPath }
            }
        }

        // Top bar widget host inside the thicker top bar region
        TopBarContent {
            id: topBarHost
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: frameWindow.leftW
            anchors.rightMargin: frameWindow.rightW
            height: frameWindow.topH
        }
    }
}

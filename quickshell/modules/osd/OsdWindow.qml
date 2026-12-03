pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import "../../core"
import "../../core/ShellUtils.js" as ShellUtils
import "../../components"

Scope {
    id: root

    readonly property var cfg: Config.osd
    readonly property var targetScreen: HyprlandBridge.focusedScreen

    property string activeKind: "volume" // "volume" | "brightness"
    property int currentPercent: 0
    property bool currentMuted: false
    property bool showing: false
    property real animatedProgress: 0.0

    readonly property real targetProgress: {
        if (activeKind === "volume" && currentMuted)
            return 0.0;
        const cap = activeKind === "volume" && Config.volume.allowBoost ? 150.0 : 100.0;
        return Math.max(0.0, Math.min(1.0, currentPercent / cap));
    }

    onTargetProgressChanged: animatedProgress = targetProgress

    Behavior on animatedProgress {
        NumberAnimation {
            duration: Theme.animationsOn ? (root.cfg.animationStyle === "spring" ? 190 : 130) : 0
            easing.type: root.cfg.animationStyle === "spring" ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: 1.15
        }
    }

    readonly property color accentColor: {
        if (activeKind === "volume")
            return currentMuted ? Theme.textMuted : Theme.accent;
        return Theme.accentAlt;
    }

    readonly property string iconGlyph: {
        if (activeKind === "brightness")
            return "\uf185";
        return ShellUtils.volumeIconGlyph(currentPercent, currentMuted);
    }

    readonly property string titleText: {
        if (activeKind === "brightness")
            return "Brightness";
        return currentMuted ? "Muted" : "Volume";
    }

    readonly property string valueText: {
        if (activeKind === "volume" && currentMuted)
            return "Muted";
        return `${currentPercent}%`;
    }

    function _present(kind: string, pct: int, muted: bool): void {
        activeKind = kind;
        currentPercent = pct;
        currentMuted = muted;
        showing = true;
        hideTimer.restart();
    }

    function trigger(kind: string, pct: int, muted: bool): void {
        if (!cfg.enabled)
            return;
        if (kind === "volume" && !cfg.showVolume)
            return;
        if (kind === "brightness" && !cfg.showBrightness)
            return;
        _present(kind, pct, muted);
    }

    Connections {
        target: AudioService
        function onOsdEvent(percent: int, muted: bool): void {
            root.trigger("volume", percent, muted);
        }
    }

    Connections {
        target: BrightnessService
        function onOsdEvent(percent: int): void {
            root.trigger("brightness", percent, false);
        }
    }

    Connections {
        target: ShellState
        function onOsdRequested(kind: string): void {
            if (kind === "brightness")
                root._present("brightness", BrightnessService.percent, false);
            else
                root._present("volume", AudioService.percent, AudioService.muted);
        }
    }

    Timer {
        id: hideTimer
        interval: Math.max(400, root.cfg.timeoutMs)
        repeat: false
        onTriggered: root.showing = false
    }

    PanelWindow {
        id: osdWin

        screen: root.targetScreen
        visible: root.showing || osdSurface.opacity > 0.01
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-osd"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property string pos: root.cfg.position

        anchors {
            top: pos === "top" || pos === "top-right"
            bottom: pos === "bottom" || pos === "bottom-right"
            left: pos === "left"
            right: pos === "right" || pos === "top-right" || pos === "bottom-right"
        }

        readonly property int pad: 20
        margins {
            top: Math.max(0, Config.effectiveFrameTop + root.cfg.edgeMargin - pad)
            bottom: Math.max(0, Config.effectiveFrameBottom + root.cfg.edgeMargin - pad)
            left: Math.max(0, Config.effectiveFrameSide + root.cfg.edgeMargin - pad)
            right: Math.max(0, Config.effectiveFrameSide + root.cfg.edgeMargin - pad)
        }

        implicitWidth: Math.ceil(osdSurface.width + pad * 2)
        implicitHeight: Math.ceil(osdSurface.height + pad * 2)

        Region { id: emptyRegion }
        Region {
            id: surfaceBlurRegion
            x: osdWin.pad
            y: osdWin.pad
            width: osdSurface.width
            height: osdSurface.height
            radius: Math.round(osdSurface.radius)
        }

        BackgroundEffect.blurRegion: Config.appearance.blurEnabled && (root.showing || osdSurface.opacity > 0.25) ? surfaceBlurRegion : emptyRegion

        Rectangle {
            id: osdSurface
            anchors.centerIn: parent

            readonly property real s: root.cfg.scale
            readonly property string st: root.cfg.style

            width: {
                switch (st) {
                case "card": return Math.round(300 * s);
                case "vertical": return Math.round(58 * s);
                case "minimal": return Math.round(220 * s);
                case "ring": return Math.round(122 * s);
                case "pill":
                default: return Math.round(284 * s);
                }
            }
            height: {
                switch (st) {
                case "card": return Math.round(82 * s);
                case "vertical": return Math.round(216 * s);
                case "minimal": return Math.round(38 * s);
                case "ring": return Math.round(122 * s);
                case "pill":
                default: return Math.round(48 * s);
                }
            }

            radius: {
                if (st === "ring") return width / 2;
                if (st === "pill" || st === "minimal")
                    return Math.min(root.cfg.cornerRadius * s, height / 2);
                if (st === "vertical")
                    return Math.min(root.cfg.cornerRadius * s, width / 2);
                return root.cfg.cornerRadius * s;
            }

            border.width: 0
            color: Theme.withAlpha(Theme.windowBase, root.cfg.opacity)

            opacity: root.showing ? 1.0 : 0.0
            scale: root.showing ? 1.0 : (root.cfg.animationStyle === "spring" ? 0.86 : 0.95)

            readonly property real slideSignY: (osdWin.pos === "top" || osdWin.pos === "top-right") ? -1 : ((osdWin.pos === "bottom" || osdWin.pos === "bottom-right") ? 1 : 0)
            readonly property real slideSignX: (osdWin.pos === "left") ? -1 : ((osdWin.pos === "right") ? 1 : 0)

            transform: Translate {
                x: root.showing ? 0 : osdSurface.slideSignX * 16
                y: root.showing ? 0 : osdSurface.slideSignY * 16
                Behavior on x {
                    NumberAnimation {
                        duration: Theme.animationsOn ? (root.cfg.animationStyle === "spring" ? 250 : 160) : 0
                        easing.type: root.cfg.animationStyle === "spring" ? Easing.OutBack : Easing.OutCubic
                        easing.overshoot: 1.35
                    }
                }
                Behavior on y {
                    NumberAnimation {
                        duration: Theme.animationsOn ? (root.cfg.animationStyle === "spring" ? 250 : 160) : 0
                        easing.type: root.cfg.animationStyle === "spring" ? Easing.OutBack : Easing.OutCubic
                        easing.overshoot: 1.35
                    }
                }
            }

            Behavior on opacity { NumberAnimation { duration: Theme.animationsOn ? 150 : 0; easing.type: Easing.OutQuad } }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.animationsOn ? (root.cfg.animationStyle === "spring" ? 260 : 160) : 0
                    easing.type: root.cfg.animationStyle === "spring" ? Easing.OutBack : Easing.OutCubic
                    easing.overshoot: 1.45
                }
            }

            // 1. PILL & MINIMAL (Horizontal single-row)
            RowLayout {
                visible: osdSurface.st === "pill" || osdSurface.st === "minimal"
                anchors.fill: parent
                anchors.leftMargin: Math.round(16 * osdSurface.s)
                anchors.rightMargin: Math.round(16 * osdSurface.s)
                spacing: Math.round(12 * osdSurface.s)

                StyledText {
                    visible: root.cfg.showIcon
                    text: root.iconGlyph
                    mono: true
                    font.pixelSize: Math.round((osdSurface.st === "minimal" ? 14 : 16) * osdSurface.s)
                    color: root.accentColor
                    Layout.alignment: Qt.AlignVCenter
                }

                StyledText {
                    visible: osdSurface.st === "pill" && root.cfg.showLabel
                    text: root.titleText
                    font.pixelSize: Math.round(12 * osdSurface.s)
                    font.weight: Font.Medium
                    color: Theme.textSecondary
                    Layout.alignment: Qt.AlignVCenter
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Math.round((osdSurface.st === "minimal" ? 6 : 8) * osdSurface.s)
                    radius: height / 2
                    clip: true
                    color: Theme.surfaceElevated

                    Rectangle {
                        readonly property real clampedProg: Math.max(0.0, Math.min(1.0, root.animatedProgress))
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: Math.max(clampedProg > 0.01 ? height : 0, parent.width * clampedProg)
                        radius: height / 2
                        color: root.accentColor
                    }
                }

                StyledText {
                    visible: root.cfg.showPercentage
                    text: root.valueText
                    mono: true
                    font.pixelSize: Math.round(12 * osdSurface.s)
                    font.weight: Font.DemiBold
                    color: Theme.textPrimary
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            // 2. CARD (Rich 2-row card)
            ColumnLayout {
                visible: osdSurface.st === "card"
                anchors.fill: parent
                anchors.margins: Math.round(16 * osdSurface.s)
                spacing: Math.round(10 * osdSurface.s)

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Math.round(10 * osdSurface.s)

                    Rectangle {
                        visible: root.cfg.showIcon
                        Layout.preferredWidth: Math.round(30 * osdSurface.s)
                        Layout.preferredHeight: Layout.preferredWidth
                        radius: width / 2
                        color: Theme.withAlpha(root.accentColor, 0.16)
                        Layout.alignment: Qt.AlignVCenter

                        StyledText {
                            anchors.centerIn: parent
                            text: root.iconGlyph
                            mono: true
                            font.pixelSize: Math.round(14 * osdSurface.s)
                            color: root.accentColor
                        }
                    }

                    StyledText {
                        visible: root.cfg.showLabel
                        text: root.titleText
                        font.pixelSize: Math.round(14 * osdSurface.s)
                        font.weight: Font.DemiBold
                        color: Theme.textPrimary
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item {
                        visible: !root.cfg.showLabel
                        Layout.fillWidth: true
                    }

                    StyledText {
                        visible: root.cfg.showPercentage
                        text: root.valueText
                        mono: true
                        font.pixelSize: Math.round(14 * osdSurface.s)
                        font.weight: Font.Bold
                        color: root.accentColor
                        Layout.alignment: Qt.AlignVCenter
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Math.round(10 * osdSurface.s)
                    radius: height / 2
                    clip: true
                    color: Theme.surfaceElevated

                    Rectangle {
                        readonly property real clampedProg: Math.max(0.0, Math.min(1.0, root.animatedProgress))
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: Math.max(clampedProg > 0.01 ? height : 0, parent.width * clampedProg)
                        radius: height / 2
                        color: root.accentColor
                    }
                }
            }

            // 3. VERTICAL (Slim column HUD)
            ColumnLayout {
                visible: osdSurface.st === "vertical"
                anchors.fill: parent
                anchors.topMargin: Math.round(14 * osdSurface.s)
                anchors.bottomMargin: Math.round(14 * osdSurface.s)
                spacing: Math.round(10 * osdSurface.s)

                StyledText {
                    visible: root.cfg.showPercentage
                    text: root.currentMuted && root.activeKind === "volume" ? "--" : `${root.currentPercent}`
                    mono: true
                    font.pixelSize: Math.round(12 * osdSurface.s)
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                    Layout.alignment: Qt.AlignHCenter
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: Math.round(10 * osdSurface.s)
                    radius: width / 2
                    clip: true
                    color: Theme.surfaceElevated

                    Rectangle {
                        readonly property real clampedProg: Math.max(0.0, Math.min(1.0, root.animatedProgress))
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: Math.max(clampedProg > 0.01 ? width : 0, parent.height * clampedProg)
                        radius: width / 2
                        color: root.accentColor
                    }
                }

                StyledText {
                    visible: root.cfg.showIcon
                    text: root.iconGlyph
                    mono: true
                    font.pixelSize: Math.round(16 * osdSurface.s)
                    color: root.accentColor
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            // 4. RING (Radial arc gauge)
            Item {
                visible: osdSurface.st === "ring"
                anchors.fill: parent

                Shape {
                    id: ringShape
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    antialiasing: true

                    readonly property real strokeW: Math.round(8 * osdSurface.s)
                    readonly property real arcRadius: Math.max(8, width / 2 - strokeW - Math.round(6 * osdSurface.s))

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Theme.surfaceElevated
                        strokeWidth: ringShape.strokeW
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            centerX: osdSurface.width / 2
                            centerY: osdSurface.height / 2
                            radiusX: ringShape.arcRadius
                            radiusY: ringShape.arcRadius
                            startAngle: -90
                            sweepAngle: 360
                        }
                    }

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.animatedProgress > 0.005 ? root.accentColor : "transparent"
                        strokeWidth: ringShape.strokeW
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            centerX: osdSurface.width / 2
                            centerY: osdSurface.height / 2
                            radiusX: ringShape.arcRadius
                            radiusY: ringShape.arcRadius
                            startAngle: -90
                            sweepAngle: 360 * Math.max(0.0, Math.min(1.0, root.animatedProgress))
                        }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: Math.round(2 * osdSurface.s)

                    StyledText {
                        visible: root.cfg.showIcon
                        text: root.iconGlyph
                        mono: true
                        font.pixelSize: Math.round(18 * osdSurface.s)
                        color: root.accentColor
                        Layout.alignment: Qt.AlignHCenter
                    }

                    StyledText {
                        visible: root.cfg.showPercentage
                        text: root.valueText
                        mono: true
                        font.pixelSize: Math.round(13 * osdSurface.s)
                        font.weight: Font.Bold
                        color: Theme.textPrimary
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }
        }
    }
}

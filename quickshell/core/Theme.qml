pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import "."

Singleton {
    id: root

    readonly property var preset: ThemePresets.byId(Config.theme.presetId)
    readonly property var raw: preset.tokens
    readonly property bool isDark: preset.polarity === "dark"

    // Typography
    readonly property string fontSans: "Adwaita Sans"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    // Shape & Spacing Scale (original proportions)
    readonly property int radiusXs: 6
    readonly property int radiusSm: 10
    readonly property int radiusMd: 14
    readonly property int radiusLg: 18
    readonly property int borderWidth: Math.max(0, Config.appearance.borderSize)

    readonly property int spaceXs: 4
    readonly property int spaceSm: 8
    readonly property int spaceMd: 12
    readonly property int spaceLg: 18
    readonly property int spaceXl: 24

    readonly property bool animationsOn: Config.appearance.animationsEnabled
    readonly property int animDuration: animationsOn ? 150 : 0
    readonly property int animFast: animationsOn ? 110 : 0
    readonly property int animNormal: animationsOn ? 180 : 0
    readonly property int animGlide: animationsOn ? 210 : 0
    readonly property real animSpringOvershoot: 1.35
    readonly property real animGlideOvershoot: 1.12

    function withAlpha(baseColor: color, alpha: real): color {
        const a = Math.max(0.0, Math.min(1.0, alpha));
        return Qt.rgba(baseColor.r, baseColor.g, baseColor.b, a);
    }

    // Dynamic surfaces driven strictly by active preset + Config opacity
    property color frameBase: raw.frameBase
    property color windowBase: raw.windowBase
    property color surfaceCard: raw.surfaceCard
    property color surfaceCardHover: raw.surfaceCardHover
    property color surfaceElevated: raw.surfaceElevated
    property color surfaceInput: raw.surfaceInput

    property color borderSubtle: raw.borderSubtle
    property color borderStrong: raw.borderStrong
    property color borderInnerFrame: raw.borderInnerFrame

    property color textPrimary: raw.textPrimary
    property color textSecondary: raw.textSecondary
    property color textMuted: raw.textMuted
    property color textOnAccent: raw.textOnAccent

    property color accent: raw.accent
    property color accentAlt: raw.accentAlt
    property color success: raw.success
    property color warning: raw.warning
    property color danger: raw.danger

    // Alpha-composited tokens for translucent shell elements
    readonly property color surfaceFrame: withAlpha(frameBase, Config.appearance.frameOpacity)
    readonly property color surfaceWindow: withAlpha(windowBase, Config.appearance.windowOpacity)
    readonly property color surfaceCardTranslucent: withAlpha(surfaceCard, Math.min(1.0, Config.appearance.windowOpacity + 0.04))
    readonly property color accentSoft: withAlpha(accent, isDark ? 0.16 : 0.14)
    readonly property color accentBorder: withAlpha(accent, isDark ? 0.55 : 0.45)
    readonly property color frameInnerBorderColor: withAlpha(
        borderInnerFrame,
        Config.appearance.innerBorderEnabled ? Config.appearance.innerBorderOpacity : 0.0
    )

    Behavior on frameBase { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on windowBase { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on surfaceCard { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on surfaceCardHover { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on surfaceElevated { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on surfaceInput { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on borderSubtle { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on borderStrong { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on borderInnerFrame { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on textPrimary { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on textSecondary { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on textMuted { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on textOnAccent { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on accent { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on accentAlt { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on success { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on warning { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
    Behavior on danger { ColorAnimation { duration: root.animDuration; easing.type: Easing.OutCubic } }
}

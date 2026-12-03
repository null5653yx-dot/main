pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../core"
import "../../../core/ShellUtils.js" as ShellUtils
import "../../../components"

ColumnLayout {
    id: root

    readonly property var cfg: Config.dashboard
    readonly property bool fx: cfg.hoverEffects

    visible: cfg.showAudioCard || cfg.showBrightnessCard
    Layout.fillWidth: true
    spacing: Theme.spaceLg

    component JuicyControlCard: ShellCard {
        id: cardRoot

        property string iconGlyph: ""
        property color accentColor: Theme.accent
        property color accentColorEnd: Theme.accentAlt
        property real value: 0
        property real from: 0
        property real to: 100
        property bool dimmed: false
        property bool iconInteractive: false

        signal moved(real newValue)
        signal scrolled(int direction)
        signal iconClicked()

        Layout.fillWidth: true
        hoverLift: true
        hoverEnabled: root.fx
        hoverBorderColor: cardRoot.accentColor

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            Rectangle {
                id: iconBadge
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                radius: 20
                Layout.alignment: Qt.AlignVCenter
                color: iconMouse.containsMouse && cardRoot.iconInteractive && root.fx
                    ? Theme.withAlpha(cardRoot.accentColor, 0.28)
                    : Theme.withAlpha(cardRoot.accentColor, 0.16)
                scale: iconMouse.pressed && cardRoot.iconInteractive
                    ? 0.90
                    : (iconMouse.containsMouse && cardRoot.iconInteractive && root.fx ? 1.08 : 1.0)

                Behavior on scale {
                    NumberAnimation {
                        duration: iconMouse.pressed ? Theme.animFast : Theme.animNormal
                        easing.type: iconMouse.pressed ? Easing.OutQuad : Easing.OutBack
                        easing.overshoot: Theme.animSpringOvershoot
                    }
                }
                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                StyledText {
                    anchors.centerIn: parent
                    text: cardRoot.iconGlyph
                    mono: true
                    font.pixelSize: 16
                    color: cardRoot.dimmed ? Theme.textMuted : cardRoot.accentColor
                    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                }

                MouseArea {
                    id: iconMouse
                    anchors.fill: parent
                    hoverEnabled: cardRoot.iconInteractive
                    enabled: cardRoot.iconInteractive
                    cursorShape: cardRoot.iconInteractive ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: cardRoot.iconClicked()
                }
            }

            CapsuleBar {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                from: cardRoot.from
                to: cardRoot.to
                stepSize: 1
                value: cardRoot.value
                dimmed: cardRoot.dimmed
                accentColor: cardRoot.accentColor
                accentColorEnd: cardRoot.accentColorEnd
                hoverEffects: root.fx
                wheelEnabled: true
                barHeight: 40
                fillInset: 5
                hoverScale: 1.006
                dragScale: 1.015
                onMoved: nextVal => cardRoot.moved(nextVal)
                onScrolled: dir => cardRoot.scrolled(dir)
            }
        }
    }

    // 1. Audio Card
    JuicyControlCard {
        visible: root.cfg.showAudioCard
        iconGlyph: ShellUtils.volumeIconGlyph(AudioService.percent, AudioService.muted)
        accentColor: Theme.accent
        from: 0
        to: Config.volume.allowBoost ? 150 : 100
        value: Math.min(to, AudioService.percent)
        dimmed: AudioService.muted
        iconInteractive: true
        onMoved: v => AudioService.setPercent(Math.round(v))
        onScrolled: dir => AudioService.stepPercent(dir * Config.volume.scrollStep)
        onIconClicked: AudioService.toggleMute()
    }

    // 2. Brightness Card
    JuicyControlCard {
        visible: root.cfg.showBrightnessCard
        iconGlyph: "\uf185"
        accentColor: Theme.accentAlt
        accentColorEnd: Theme.accent
        from: Config.brightness.minBrightness
        to: 100
        value: Math.max(from, BrightnessService.percent)
        dimmed: false
        iconInteractive: false
        onMoved: v => BrightnessService.setPercent(Math.round(v))
        onScrolled: dir => BrightnessService.stepPercent(dir * Config.brightness.scrollStep)
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../core"
import "../../../components"

ColumnLayout {
    id: root

    spacing: Theme.spaceLg

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        StyledText {
            text: "Volume"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetVolumeToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Output"

        ShellSlider {
            label: "Volume Level"
            from: 0
            to: Config.volume.allowBoost ? 150 : 100
            stepSize: 1
            value: Math.min(Config.volume.allowBoost ? 150 : 100, AudioService.percent)
            displayValue: `${AudioService.percent}%`
            onMoved: v => AudioService.setPercent(Math.round(v))
        }

        ShellToggle {
            label: "Mute Audio"
            checked: AudioService.muted
            onToggled: () => AudioService.toggleMute()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Behavior"

        ShellToggle {
            label: "Scroll Wheel to Adjust"
            checked: Config.volume.scrollToAdjust
            onToggled: v => Config.volume.scrollToAdjust = v
        }

        ShellToggle {
            label: "Click to Mute"
            checked: Config.volume.clickToMute
            onToggled: v => Config.volume.clickToMute = v
        }

        ShellToggle {
            label: "Allow Volume Boost (up to 150%)"
            checked: Config.volume.allowBoost
            onToggled: v => Config.volume.allowBoost = v
        }

        ShellSlider {
            label: "Scroll Step"
            from: 1
            to: 15
            stepSize: 1
            value: Config.volume.scrollStep
            displayValue: `${Config.volume.scrollStep}%`
            onMoved: v => Config.volume.scrollStep = Math.round(v)
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Style"

        ShellToggle {
            label: "Show Percentage"
            checked: Config.volume.showPercentage
            onToggled: v => Config.volume.showPercentage = v
        }

        ShellToggle {
            label: "Container Pill"
            checked: Config.volume.showContainer
            onToggled: v => Config.volume.showContainer = v
        }

        ShellSlider {
            label: "Font Size"
            from: 11
            to: 16
            stepSize: 1
            value: Config.volume.fontSize
            displayValue: `${Config.volume.fontSize} px`
            onMoved: v => Config.volume.fontSize = Math.round(v)
        }
    }
}

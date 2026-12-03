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
            text: "Brightness"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetBrightnessToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Display"

        ShellSlider {
            label: "Screen Brightness"
            from: Config.brightness.minBrightness
            to: 100
            stepSize: 1
            value: Math.max(Config.brightness.minBrightness, BrightnessService.percent)
            displayValue: `${BrightnessService.percent}%`
            onMoved: v => BrightnessService.setPercent(Math.round(v))
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Behavior"

        ShellToggle {
            label: "Scroll Wheel to Adjust"
            checked: Config.brightness.scrollToAdjust
            onToggled: v => Config.brightness.scrollToAdjust = v
        }

        ShellSlider {
            label: "Scroll Step"
            from: 1
            to: 15
            stepSize: 1
            value: Config.brightness.scrollStep
            displayValue: `${Config.brightness.scrollStep}%`
            onMoved: v => Config.brightness.scrollStep = Math.round(v)
        }

        ShellSlider {
            label: "Minimum Brightness Floor"
            from: 1
            to: 20
            stepSize: 1
            value: Config.brightness.minBrightness
            displayValue: `${Config.brightness.minBrightness}%`
            onMoved: v => Config.brightness.minBrightness = Math.round(v)
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Style"

        ShellToggle {
            label: "Show Percentage"
            checked: Config.brightness.showPercentage
            onToggled: v => Config.brightness.showPercentage = v
        }

        ShellToggle {
            label: "Container Pill"
            checked: Config.brightness.showContainer
            onToggled: v => Config.brightness.showContainer = v
        }

        ShellSlider {
            label: "Font Size"
            from: 11
            to: 16
            stepSize: 1
            value: Config.brightness.fontSize
            displayValue: `${Config.brightness.fontSize} px`
            onMoved: v => Config.brightness.fontSize = Math.round(v)
        }
    }
}

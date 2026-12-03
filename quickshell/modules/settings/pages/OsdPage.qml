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
        spacing: Theme.spaceSm

        StyledText {
            text: "OSD"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Volume"
            iconGlyph: "\uf028"
            onClicked: ShellState.showOsd("volume")
        }

        ShellButton {
            label: "Brightness"
            iconGlyph: "\uf185"
            onClicked: ShellState.showOsd("brightness")
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetOsdToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Triggers"

        ShellToggle {
            label: "Enable OSD"
            checked: Config.osd.enabled
            onToggled: v => Config.osd.enabled = v
        }

        ShellToggle {
            label: "Volume OSD"
            checked: Config.osd.showVolume
            onToggled: v => Config.osd.showVolume = v
        }

        ShellToggle {
            label: "Brightness OSD"
            checked: Config.osd.showBrightness
            onToggled: v => Config.osd.showBrightness = v
        }

        ShellSlider {
            label: "Auto-Hide Timeout"
            from: 800
            to: 4000
            stepSize: 100
            value: Config.osd.timeoutMs
            displayValue: `${(Config.osd.timeoutMs / 1000).toFixed(1)}s`
            onMoved: v => Config.osd.timeoutMs = Math.round(v)
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Variation & Position"

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Style"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "pill", label: "Pill" },
                    { id: "card", label: "Card" },
                    { id: "vertical", label: "Vertical" },
                    { id: "minimal", label: "Minimal" },
                    { id: "ring", label: "Ring" }
                ]
                currentId: Config.osd.style
                onSelected: id => Config.osd.style = id
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Screen Position"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "bottom", label: "Bottom" },
                    { id: "top", label: "Top" },
                    { id: "left", label: "Left" },
                    { id: "right", label: "Right" },
                    { id: "top-right", label: "Top R" },
                    { id: "bottom-right", label: "Bot R" }
                ]
                currentId: Config.osd.position
                onSelected: id => Config.osd.position = id
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            StyledText {
                text: "Animation"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            ShellSegmentedControl {
                options: [
                    { id: "spring", label: "Spring" },
                    { id: "smooth", label: "Smooth" }
                ]
                currentId: Config.osd.animationStyle
                onSelected: id => Config.osd.animationStyle = id
            }
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Elements & Sizing"

        ShellToggle {
            label: "Show Icon"
            checked: Config.osd.showIcon
            onToggled: v => Config.osd.showIcon = v
        }

        ShellToggle {
            label: "Show Label"
            checked: Config.osd.showLabel
            onToggled: v => Config.osd.showLabel = v
        }

        ShellToggle {
            label: "Show Percentage"
            checked: Config.osd.showPercentage
            onToggled: v => Config.osd.showPercentage = v
        }

        ShellSlider {
            label: "Opacity"
            from: 0.40
            to: 1.0
            stepSize: 0.01
            value: Config.osd.opacity
            displayValue: `${Math.round(Config.osd.opacity * 100)}%`
            onMoved: v => Config.osd.opacity = v
        }

        ShellSlider {
            label: "Scale"
            from: 0.80
            to: 1.35
            stepSize: 0.05
            value: Config.osd.scale
            displayValue: `${Config.osd.scale.toFixed(2)}x`
            onMoved: v => Config.osd.scale = v
        }

        ShellSlider {
            label: "Corner Radius"
            from: 6
            to: 28
            stepSize: 1
            value: Config.osd.cornerRadius
            displayValue: `${Config.osd.cornerRadius} px`
            onMoved: v => Config.osd.cornerRadius = Math.round(v)
        }

        ShellSlider {
            label: "Edge Margin"
            from: 12
            to: 80
            stepSize: 2
            value: Config.osd.edgeMargin
            displayValue: `${Config.osd.edgeMargin} px`
            onMoved: v => Config.osd.edgeMargin = Math.round(v)
        }
    }
}

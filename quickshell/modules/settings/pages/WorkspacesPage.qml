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
            text: "Workspaces"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetWorkspacesToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Behavior"

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            StyledText {
                text: "Workspace Mode"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            ShellSegmentedControl {
                options: [
                    { id: "dynamic", label: "Dynamic" },
                    { id: "fixed", label: "Fixed" }
                ]
                currentId: Config.workspaces.mode
                onSelected: id => Config.workspaces.mode = id
            }
        }

        ShellSlider {
            visible: Config.workspaces.mode === "fixed"
            label: "Fixed Count"
            from: 3
            to: 10
            stepSize: 1
            value: Config.workspaces.fixedCount
            displayValue: `${Config.workspaces.fixedCount}`
            onMoved: v => Config.workspaces.fixedCount = Math.round(v)
        }

        ShellToggle {
            label: "Scroll Wheel to Switch"
            checked: Config.workspaces.scrollToSwitch
            onToggled: v => Config.workspaces.scrollToSwitch = v
        }

        ShellToggle {
            label: "Show Special Workspaces"
            checked: Config.workspaces.showSpecial
            onToggled: v => Config.workspaces.showSpecial = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Style"

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Indicator Style"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "pills", label: "Pills" },
                    { id: "dots", label: "Dots" },
                    { id: "lines", label: "Lines" },
                    { id: "blocks", label: "Blocks" },
                    { id: "underline", label: "Underline" }
                ]
                currentId: Config.workspaces.style
                onSelected: id => Config.workspaces.style = id
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Labels"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "none", label: "None" },
                    { id: "numbers", label: "Numbers" },
                    { id: "roman", label: "Roman" },
                    { id: "kanji", label: "Kanji" }
                ]
                currentId: Config.workspaces.labelType
                onSelected: id => Config.workspaces.labelType = id
            }
        }

        ShellToggle {
            label: "Container Pill"
            checked: Config.workspaces.showContainer
            onToggled: v => Config.workspaces.showContainer = v
        }

        ShellToggle {
            label: "Occupied Dot Badge"
            checked: Config.workspaces.showOccupiedDot
            onToggled: v => Config.workspaces.showOccupiedDot = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Sizing"

        ShellSlider {
            label: "Indicator Size"
            from: 18
            to: 32
            stepSize: 1
            value: Config.workspaces.itemSize
            displayValue: `${Config.workspaces.itemSize} px`
            onMoved: v => Config.workspaces.itemSize = Math.round(v)
        }

        ShellSlider {
            label: "Active Stretch"
            from: 1.1
            to: 2.4
            stepSize: 0.05
            value: Config.workspaces.activeScale
            displayValue: `${Config.workspaces.activeScale.toFixed(2)}x`
            onMoved: v => Config.workspaces.activeScale = v
        }

        ShellSlider {
            label: "Spacing"
            from: 2
            to: 14
            stepSize: 1
            value: Config.workspaces.spacing
            displayValue: `${Config.workspaces.spacing} px`
            onMoved: v => Config.workspaces.spacing = Math.round(v)
        }
    }
}

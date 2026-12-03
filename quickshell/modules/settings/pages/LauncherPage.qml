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
            text: "App Launcher"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Open"
            iconGlyph: "\uf135"
            onClicked: ShellState.openLauncher()
        }

        ShellButton {
            label: "Clear"
            iconGlyph: "\uf1f8"
            onClicked: LauncherService.clearHistory()
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetLauncherToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Variation & Position"

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Layout"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "spotlight", label: "Spotlight" },
                    { id: "list", label: "List" },
                    { id: "grid", label: "Grid" },
                    { id: "split", label: "Split" },
                    { id: "launchpad", label: "Launchpad" },
                    { id: "drawer", label: "Drawer" }
                ]
                currentId: Config.launcher.layout
                onSelected: id => Config.launcher.layout = id
            }
        }

        RowLayout {
            visible: Config.launcher.layout !== "launchpad" && Config.launcher.layout !== "drawer"
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            StyledText {
                text: "Screen Position"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            ShellSegmentedControl {
                options: [
                    { id: "top", label: "Top" },
                    { id: "center", label: "Center" },
                    { id: "bottom", label: "Bottom" }
                ]
                currentId: Config.launcher.position
                onSelected: id => Config.launcher.position = id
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
                currentId: Config.launcher.animationStyle
                onSelected: id => Config.launcher.animationStyle = id
            }
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Behavior & Elements"

        ShellToggle {
            label: "Prioritize Frequent & Recent"
            description: "Ranks recently and frequently launched apps higher"
            checked: Config.launcher.prioritizeFrequent
            onToggled: v => Config.launcher.prioritizeFrequent = v
        }

        ShellToggle {
            label: "Show Pinned Favorites"
            description: "Pin apps with Ctrl+P or right-click menu"
            checked: Config.launcher.showPinnedSection
            onToggled: v => Config.launcher.showPinnedSection = v
        }

        ShellToggle {
            label: "Show App Sub-Actions"
            description: "Expose desktop actions like New Window or Incognito"
            checked: Config.launcher.showActions
            onToggled: v => Config.launcher.showActions = v
        }

        ShellToggle {
            label: "Show App Icons"
            checked: Config.launcher.showIcons
            onToggled: v => Config.launcher.showIcons = v
        }

        ShellToggle {
            label: "Show Descriptions"
            checked: Config.launcher.showDescriptions
            onToggled: v => Config.launcher.showDescriptions = v
        }

        ShellToggle {
            label: "Clear Search on Close"
            checked: Config.launcher.clearQueryOnClose
            onToggled: v => Config.launcher.clearQueryOnClose = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Geometry & Style"

        ShellSlider {
            visible: Config.launcher.layout !== "launchpad"
            label: "Width"
            from: 420
            to: 960
            stepSize: 20
            value: Config.launcher.width
            displayValue: `${Config.launcher.width} px`
            onMoved: v => Config.launcher.width = Math.round(v)
        }

        ShellSlider {
            visible: Config.launcher.layout !== "launchpad"
            label: "Max Height"
            from: 280
            to: 720
            stepSize: 20
            value: Config.launcher.maxHeight
            displayValue: `${Config.launcher.maxHeight} px`
            onMoved: v => Config.launcher.maxHeight = Math.round(v)
        }

        ShellSlider {
            visible: Config.launcher.layout === "grid" || Config.launcher.layout === "launchpad" || Config.launcher.layout === "drawer"
            label: "Grid Columns"
            from: 3
            to: 8
            stepSize: 1
            value: Config.launcher.gridColumns
            displayValue: `${Config.launcher.gridColumns}`
            onMoved: v => Config.launcher.gridColumns = Math.round(v)
        }

        ShellSlider {
            label: "Icon Size"
            from: 24
            to: 56
            stepSize: 2
            value: Config.launcher.iconSize
            displayValue: `${Config.launcher.iconSize} px`
            onMoved: v => Config.launcher.iconSize = Math.round(v)
        }

        ShellSlider {
            label: "Corner Radius"
            from: 6
            to: 32
            stepSize: 1
            value: Config.launcher.cornerRadius
            displayValue: `${Config.launcher.cornerRadius} px`
            onMoved: v => Config.launcher.cornerRadius = Math.round(v)
        }

        ShellSlider {
            label: "Opacity"
            from: 0.40
            to: 1.0
            stepSize: 0.01
            value: Config.launcher.opacity
            displayValue: `${Math.round(Config.launcher.opacity * 100)}%`
            onMoved: v => Config.launcher.opacity = v
        }
    }
}

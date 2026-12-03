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
            text: "Active Window"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetActiveWindowToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Content"

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Display"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "title", label: "Window Title" },
                    { id: "app", label: "App Name" },
                    { id: "both", label: "App + Title" }
                ]
                currentId: Config.activeWindow.displayMode
                onSelected: id => Config.activeWindow.displayMode = id
            }
        }

        ShellToggle {
            label: "Show App Icon"
            checked: Config.activeWindow.showIcon
            onToggled: v => Config.activeWindow.showIcon = v
        }

        ShellToggle {
            label: "Hide on Empty Desktop"
            checked: Config.activeWindow.hideWhenEmpty
            onToggled: v => Config.activeWindow.hideWhenEmpty = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Style"

        ShellToggle {
            label: "Container Pill"
            checked: Config.activeWindow.showContainer
            onToggled: v => Config.activeWindow.showContainer = v
        }

        ShellToggle {
            label: "Monospace Font"
            checked: Config.activeWindow.useMonoFont
            onToggled: v => Config.activeWindow.useMonoFont = v
        }

        ShellSlider {
            label: "Max Width"
            from: 160
            to: 600
            stepSize: 10
            value: Config.activeWindow.maxWidth
            displayValue: `${Config.activeWindow.maxWidth} px`
            onMoved: v => Config.activeWindow.maxWidth = Math.round(v)
        }

        ShellSlider {
            label: "Font Size"
            from: 11
            to: 16
            stepSize: 1
            value: Config.activeWindow.fontSize
            displayValue: `${Config.activeWindow.fontSize} px`
            onMoved: v => Config.activeWindow.fontSize = Math.round(v)
        }
    }
}

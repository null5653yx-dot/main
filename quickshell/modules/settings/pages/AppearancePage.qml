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
            text: "Appearance"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetAppearanceToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Opacity"

        ShellSlider {
            label: "Frame Opacity"
            from: 0.25
            to: 1.0
            stepSize: 0.01
            value: Config.appearance.frameOpacity
            displayValue: `${Math.round(Config.appearance.frameOpacity * 100)}%`
            onMoved: v => Config.appearance.frameOpacity = v
        }

        ShellSlider {
            label: "Window Opacity"
            from: 0.40
            to: 1.0
            stepSize: 0.01
            value: Config.appearance.windowOpacity
            displayValue: `${Math.round(Config.appearance.windowOpacity * 100)}%`
            onMoved: v => Config.appearance.windowOpacity = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Blur"

        ShellToggle {
            label: "Enable Shell Blur"
            checked: Config.appearance.blurEnabled
            onToggled: v => Config.appearance.blurEnabled = v
        }

        ShellSlider {
            label: "Blur Size"
            from: 1
            to: 16
            stepSize: 1
            value: Config.appearance.blurSize
            displayValue: `${Config.appearance.blurSize} px`
            onMoved: v => Config.appearance.blurSize = Math.round(v)
        }

        ShellSlider {
            label: "Blur Passes"
            from: 1
            to: 5
            stepSize: 1
            value: Config.appearance.blurPasses
            displayValue: `${Config.appearance.blurPasses}x`
            onMoved: v => Config.appearance.blurPasses = Math.round(v)
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Border & Motion"

        ShellSlider {
            label: "Master Border Width"
            description: "Uniform border thickness across Hyprland, Mako, Launcher, and controls"
            from: 0
            to: 8
            stepSize: 1
            value: Config.appearance.borderSize
            displayValue: `${Config.appearance.borderSize} px`
            onMoved: v => Config.appearance.borderSize = Math.round(v)
        }

        ShellToggle {
            label: "Inner Frame Border"
            checked: Config.appearance.innerBorderEnabled
            onToggled: v => Config.appearance.innerBorderEnabled = v
        }

        ShellSlider {
            label: "Inner Border Opacity"
            from: 0.05
            to: 0.85
            stepSize: 0.01
            value: Config.appearance.innerBorderOpacity
            displayValue: `${Math.round(Config.appearance.innerBorderOpacity * 100)}%`
            onMoved: v => Config.appearance.innerBorderOpacity = v
        }

        ShellToggle {
            label: "Theme Transitions"
            checked: Config.appearance.animationsEnabled
            onToggled: v => Config.appearance.animationsEnabled = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Desktop Integration"

        ShellToggle {
            label: "Sync Hyprland Window Borders"
            checked: Config.appearance.syncHyprlandBorders
            onToggled: v => Config.appearance.syncHyprlandBorders = v
        }

        ShellToggle {
            label: "Sync Kitty Terminal Theme"
            checked: Config.appearance.syncKittyTheme
            onToggled: v => Config.appearance.syncKittyTheme = v
        }
    }
}

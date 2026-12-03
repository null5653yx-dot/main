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
            text: "Dashboard"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Open"
            iconGlyph: "\uf0e4"
            onClicked: ShellState.openDashboard()
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetDashboardToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Hero Clock & Greeting"

        ShellToggle {
            label: "Show Greeting"
            checked: Config.dashboard.showGreeting
            onToggled: v => Config.dashboard.showGreeting = v
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Greeting Style"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "time", label: "Time + User" },
                    { id: "host", label: "User@Host" },
                    { id: "minimal", label: "Time Only" }
                ]
                currentId: Config.dashboard.greetingStyle
                onSelected: id => Config.dashboard.greetingStyle = id
            }
        }

        ShellToggle {
            label: "Show Seconds on Clock"
            description: "You can also click the dashboard clock to toggle"
            checked: Config.dashboard.showSeconds
            onToggled: v => Config.dashboard.showSeconds = v
        }

        ShellToggle {
            label: "Monospace Clock"
            checked: Config.dashboard.clockMono
            onToggled: v => Config.dashboard.clockMono = v
        }

        ShellToggle {
            label: "Show Date"
            checked: Config.dashboard.showDate
            onToggled: v => Config.dashboard.showDate = v
        }

        ShellSlider {
            label: "Clock Size"
            from: 28
            to: 52
            stepSize: 1
            value: Config.dashboard.clockSize
            displayValue: `${Config.dashboard.clockSize} px`
            onMoved: v => Config.dashboard.clockSize = Math.round(v)
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Hero Pills & Info Strip"

        ShellToggle {
            label: "Power Profile Pill"
            description: "Click to cycle Power Saver, Balanced, and Performance"
            checked: Config.dashboard.showPowerProfile
            onToggled: v => Config.dashboard.showPowerProfile = v
        }

        ShellToggle {
            label: "Uptime Pill"
            checked: Config.dashboard.showUptime
            onToggled: v => Config.dashboard.showUptime = v
        }

        ShellToggle {
            label: "Battery Pill"
            checked: Config.dashboard.showBattery
            onToggled: v => Config.dashboard.showBattery = v
        }

        ShellToggle {
            label: "Active Theme Chip"
            checked: Config.dashboard.showThemeChip
            onToggled: v => Config.dashboard.showThemeChip = v
        }

        ShellToggle {
            label: "Settings Shortcut Button"
            checked: Config.dashboard.showSettingsButton
            onToggled: v => Config.dashboard.showSettingsButton = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Control Cards"

        ShellToggle {
            label: "Volume Capsule Card"
            description: "Handcrafted volume slider with click-to-mute badge"
            checked: Config.dashboard.showAudioCard
            onToggled: v => Config.dashboard.showAudioCard = v
        }

        ShellToggle {
            label: "Brightness Capsule Card"
            description: "Handcrafted display brightness slider"
            checked: Config.dashboard.showBrightnessCard
            onToggled: v => Config.dashboard.showBrightnessCard = v
        }

        ShellToggle {
            label: "Media Player Card"
            description: "MPRIS album art, seek bar, and playback controls"
            checked: Config.dashboard.showMediaCard
            onToggled: v => Config.dashboard.showMediaCard = v
        }

        ShellToggle {
            label: "Calendar Card"
            description: "Monthly calendar grid with month navigation"
            checked: Config.dashboard.showCalendarCard
            onToggled: v => Config.dashboard.showCalendarCard = v
        }

        ShellToggle {
            label: "System Monitor Card"
            description: "Live CPU, memory, disk, and temperature gauges"
            checked: Config.dashboard.showSystemCard
            onToggled: v => Config.dashboard.showSystemCard = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Background ASCII"

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Animation"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "none", label: "Off" },
                    { id: "koi", label: "Koi" },
                    { id: "stars", label: "Stars" },
                    { id: "rain", label: "Rain" },
                    { id: "waves", label: "Waves" },
                    { id: "sakura", label: "Petals" }
                ]
                currentId: Config.dashboard.asciiAnim
                onSelected: id => Config.dashboard.asciiAnim = id
            }
        }

        ShellSlider {
            label: "Opacity"
            from: 0.05
            to: 0.45
            stepSize: 0.01
            value: Config.dashboard.asciiOpacity
            displayValue: `${Math.round(Config.dashboard.asciiOpacity * 100)}%`
            onMoved: v => Config.dashboard.asciiOpacity = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Interactions"

        ShellToggle {
            label: "Hover Effects & Animations"
            description: "Playful card lift, pill bounce, and icon micro-animations"
            checked: Config.dashboard.hoverEffects
            onToggled: v => Config.dashboard.hoverEffects = v
        }
    }
}

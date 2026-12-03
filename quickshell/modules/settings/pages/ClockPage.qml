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
            text: "Clock"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetClockToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Format"

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            StyledText {
                text: "Time Format"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            ShellSegmentedControl {
                options: [
                    { id: "24h", label: "24-hour" },
                    { id: "12h", label: "12-hour" }
                ]
                currentId: Config.clock.use24Hour ? "24h" : "12h"
                onSelected: id => Config.clock.use24Hour = (id === "24h")
            }
        }

        ShellToggle {
            label: "Show Seconds"
            checked: Config.clock.showSeconds
            onToggled: v => Config.clock.showSeconds = v
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Date Format (on click)"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "short", label: "Thu, Nov 26" },
                    { id: "full", label: "Thursday, November 26" },
                    { id: "numeric", label: "26/11/2026" },
                    { id: "iso", label: "2026-11-26" }
                ]
                currentId: Config.clock.dateFormat
                onSelected: id => Config.clock.dateFormat = id
            }
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Style"

        ShellToggle {
            label: "Container Pill"
            checked: Config.clock.showContainer
            onToggled: v => Config.clock.showContainer = v
        }

        ShellToggle {
            label: "Monospace Font"
            checked: Config.clock.useMonoFont
            onToggled: v => Config.clock.useMonoFont = v
        }

        ShellSlider {
            label: "Font Size"
            from: 11
            to: 16
            stepSize: 1
            value: Config.clock.fontSize
            displayValue: `${Config.clock.fontSize} px`
            onMoved: v => Config.clock.fontSize = Math.round(v)
        }
    }
}

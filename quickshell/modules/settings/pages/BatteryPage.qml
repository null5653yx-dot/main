pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../../../core"
import "../../../components"

ColumnLayout {
    id: root

    readonly property var dev: UPower.displayDevice
    readonly property bool ready: dev !== null && dev.ready && dev.isPresent
    readonly property int pct: ready ? Math.max(0, Math.min(100, Math.round(dev.percentage * 100))) : 0

    spacing: Theme.spaceLg

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        StyledText {
            text: "Battery"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetBatteryToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Status"

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            StyledText {
                text: root.ready ? UPowerDeviceState.toString(root.dev.state) : "No Battery Detected"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textSecondary
                Layout.fillWidth: true
            }

            StyledText {
                visible: root.ready
                text: `${root.pct}%`
                mono: true
                font.pixelSize: 14
                font.weight: Font.Bold
                color: Theme.accent
            }
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Behavior"

        ShellSlider {
            label: "Low Battery Threshold"
            from: 5
            to: 40
            stepSize: 1
            value: Config.battery.lowThreshold
            displayValue: `${Config.battery.lowThreshold}%`
            onMoved: v => Config.battery.lowThreshold = Math.round(v)
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Style"

        ShellToggle {
            label: "Show Percentage"
            checked: Config.battery.showPercentage
            onToggled: v => Config.battery.showPercentage = v
        }

        ShellToggle {
            label: "Container Pill"
            checked: Config.battery.showContainer
            onToggled: v => Config.battery.showContainer = v
        }

        ShellSlider {
            label: "Font Size"
            from: 11
            to: 16
            stepSize: 1
            value: Config.battery.fontSize
            displayValue: `${Config.battery.fontSize} px`
            onMoved: v => Config.battery.fontSize = Math.round(v)
        }
    }
}

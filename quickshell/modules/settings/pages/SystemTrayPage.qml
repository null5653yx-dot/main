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
            text: "System Tray"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetSystemTrayToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Behavior"

        ShellToggle {
            label: "Show System Tray"
            checked: Config.systemTray.enabled
            onToggled: v => Config.systemTray.enabled = v
        }

        ShellToggle {
            label: "Show Passive Items"
            checked: Config.systemTray.showPassive
            onToggled: v => Config.systemTray.showPassive = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Style & Sizing"

        ShellToggle {
            label: "Container Pill"
            checked: Config.systemTray.showContainer
            onToggled: v => Config.systemTray.showContainer = v
        }

        ShellSlider {
            label: "Icon Size"
            from: 12
            to: 22
            stepSize: 1
            value: Config.systemTray.iconSize
            displayValue: `${Config.systemTray.iconSize} px`
            onMoved: v => Config.systemTray.iconSize = Math.round(v)
        }

        ShellSlider {
            label: "Item Spacing"
            from: 2
            to: 14
            stepSize: 1
            value: Config.systemTray.spacing
            displayValue: `${Config.systemTray.spacing} px`
            onMoved: v => Config.systemTray.spacing = Math.round(v)
        }
    }
}

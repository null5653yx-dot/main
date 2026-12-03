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
            text: "Notifications"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Test"
            iconGlyph: "\uf0f3"
            onClicked: MakoService.sendTestNotification()
        }

        ShellButton {
            label: "Clear"
            iconGlyph: "\uf00d"
            onClicked: MakoService.dismissAll()
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetMakoToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Sync & Behavior"

        ShellToggle {
            label: "Sync Theme & Config to Mako"
            description: "Writes ~/.config/mako/config and reloads Mako automatically"
            checked: Config.mako.enabled
            onToggled: v => Config.mako.enabled = v
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: "Anchor Position"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
            }

            ShellSegmentedControl {
                Layout.fillWidth: true
                options: [
                    { id: "top-right", label: "Top R" },
                    { id: "top-center", label: "Top C" },
                    { id: "top-left", label: "Top L" },
                    { id: "bottom-right", label: "Bot R" },
                    { id: "bottom-center", label: "Bot C" },
                    { id: "bottom-left", label: "Bot L" }
                ]
                currentId: Config.mako.anchor
                onSelected: id => Config.mako.anchor = id
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            StyledText {
                text: "Sort Order"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            ShellSegmentedControl {
                options: [
                    { id: "-time", label: "Newest" },
                    { id: "+time", label: "Oldest" },
                    { id: "-priority", label: "Priority" }
                ]
                currentId: Config.mako.sortOrder
                onSelected: id => Config.mako.sortOrder = id
            }
        }

        ShellSlider {
            label: "Timeout"
            from: 1000
            to: 15000
            stepSize: 500
            value: Config.mako.defaultTimeout
            displayValue: `${(Config.mako.defaultTimeout / 1000).toFixed(1)}s`
            onMoved: v => Config.mako.defaultTimeout = Math.round(v)
        }

        ShellSlider {
            label: "Max Visible"
            from: 1
            to: 10
            stepSize: 1
            value: Config.mako.maxVisible
            displayValue: `${Config.mako.maxVisible}`
            onMoved: v => Config.mako.maxVisible = Math.round(v)
        }

        ShellToggle {
            label: "Show App Icons"
            checked: Config.mako.showIcons
            onToggled: v => Config.mako.showIcons = v
        }

        ShellToggle {
            label: "Enable Pango Markup"
            checked: Config.mako.markup
            onToggled: v => Config.mako.markup = v
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Geometry & Style"

        ShellSlider {
            label: "Notification Width"
            from: 240
            to: 520
            stepSize: 10
            value: Config.mako.width
            displayValue: `${Config.mako.width} px`
            onMoved: v => Config.mako.width = Math.round(v)
        }

        ShellSlider {
            label: "Max Height"
            from: 80
            to: 300
            stepSize: 10
            value: Config.mako.height
            displayValue: `${Config.mako.height} px`
            onMoved: v => Config.mako.height = Math.round(v)
        }

        ShellSlider {
            label: "Padding"
            from: 6
            to: 28
            stepSize: 1
            value: Config.mako.padding
            displayValue: `${Config.mako.padding} px`
            onMoved: v => Config.mako.padding = Math.round(v)
        }

        ShellSlider {
            label: "Stack Spacing"
            from: 2
            to: 20
            stepSize: 1
            value: Config.mako.margin
            displayValue: `${Config.mako.margin} px`
            onMoved: v => Config.mako.margin = Math.round(v)
        }

        ShellSlider {
            label: "Frame Gap"
            description: "Extra offset inside the screen frame edges"
            from: 4
            to: 48
            stepSize: 2
            value: Config.mako.outerMargin
            displayValue: `${Config.mako.outerMargin} px`
            onMoved: v => Config.mako.outerMargin = Math.round(v)
        }

        ShellSlider {
            label: "Corner Radius"
            from: 0
            to: 24
            stepSize: 1
            value: Config.mako.borderRadius
            displayValue: `${Config.mako.borderRadius} px`
            onMoved: v => Config.mako.borderRadius = Math.round(v)
        }

        ShellSlider {
            label: "Font Size"
            from: 10
            to: 18
            stepSize: 1
            value: Config.mako.fontSize
            displayValue: `${Config.mako.fontSize} px`
            onMoved: v => Config.mako.fontSize = Math.round(v)
        }

        ShellSlider {
            label: "Opacity"
            from: 0.40
            to: 1.0
            stepSize: 0.01
            value: Config.mako.opacity
            displayValue: `${Math.round(Config.mako.opacity * 100)}%`
            onMoved: v => Config.mako.opacity = v
        }
    }
}

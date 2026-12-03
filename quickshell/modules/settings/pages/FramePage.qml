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
            text: "Frame"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellButton {
            label: "Reset"
            iconGlyph: "\uf0e2"
            onClicked: Config.resetFrameToDefaults()
        }
    }

    ShellCard {
        Layout.fillWidth: true
        title: "Dimensions"

        ShellSlider {
            label: "Top Bar"
            from: 28
            to: 64
            stepSize: 1
            value: Config.frame.topThickness
            displayValue: `${Config.frame.topThickness} px`
            onMoved: v => Config.frame.topThickness = Math.round(v)
        }

        ShellSlider {
            label: "Side Bars"
            from: 2
            to: 24
            stepSize: 1
            value: Config.frame.sideThickness
            displayValue: `${Config.frame.sideThickness} px`
            onMoved: v => Config.frame.sideThickness = Math.round(v)
        }

        ShellSlider {
            label: "Bottom Bar"
            from: 2
            to: 24
            stepSize: 1
            value: Config.frame.bottomThickness
            displayValue: `${Config.frame.bottomThickness} px`
            onMoved: v => Config.frame.bottomThickness = Math.round(v)
        }

        ShellSlider {
            label: "Corner Fillet"
            from: 0
            to: 32
            stepSize: 1
            value: Config.frame.filletRadius
            displayValue: `${Config.frame.filletRadius} px`
            onMoved: v => Config.frame.filletRadius = Math.round(v)
        }
    }
}

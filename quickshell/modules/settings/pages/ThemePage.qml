pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../core"
import "../../../components"

ColumnLayout {
    id: root

    property string polarityFilter: "all"
    property bool applyPresetOpacity: false

    readonly property var filteredPresets: {
        const list = ThemePresets.presets;
        if (polarityFilter === "all")
            return list;
        return list.filter(p => p.polarity === polarityFilter);
    }

    spacing: Theme.spaceLg

    // Header bar with polarity filter
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        StyledText {
            text: "Themes"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.fillWidth: true
        }

        ShellSegmentedControl {
            options: [
                { id: "all", label: "All" },
                { id: "dark", label: "Dark" },
                { id: "light", label: "Light" }
            ]
            currentId: root.polarityFilter
            onSelected: optionId => root.polarityFilter = optionId
        }
    }

    ShellCard {
        Layout.fillWidth: true

        ShellToggle {
            label: "Use preset's default opacity"
            checked: root.applyPresetOpacity
            onToggled: value => root.applyPresetOpacity = value
        }
    }

    // Theme Grid
    GridLayout {
        Layout.fillWidth: true
        columns: width >= 540 ? 3 : 2
        columnSpacing: Theme.spaceMd
        rowSpacing: Theme.spaceMd

        Repeater {
            model: root.filteredPresets

            delegate: ThemeSwatchCard {
                required property var modelData
                Layout.fillWidth: true
                preset: modelData
                active: modelData.id === Config.theme.presetId
                onSelected: presetId => Config.selectPreset(presetId, root.applyPresetOpacity)
            }
        }
    }
}

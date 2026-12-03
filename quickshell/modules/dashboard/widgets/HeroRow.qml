pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "../../../core"
import "../../../core/ShellUtils.js" as ShellUtils
import "../../../components"

ShellCard {
    id: root

    Layout.fillWidth: true

    readonly property var cfg: Config.dashboard
    readonly property bool fx: cfg.hoverEffects

    property string uptimeText: ""
    property string hostText: ""
    property bool showBatteryTime: false
    property real uptimeSpin: 0

    hoverLift: true
    hoverEnabled: fx

    SystemClock {
        id: clock
        enabled: root.visible
        precision: (root.visible && root.cfg.showSeconds) ? SystemClock.Seconds : SystemClock.Minutes
    }

    readonly property int hourNow: clock.date.getHours()
    readonly property string timeGreeting: {
        if (hourNow < 5) return "Good Night";
        if (hourNow < 12) return "Good Morning";
        if (hourNow < 17) return "Good Afternoon";
        if (hourNow < 22) return "Good Evening";
        return "Good Night";
    }
    readonly property string userName: Quickshell.env("USER") || "User"
    readonly property string greetingText: {
        if (cfg.greetingStyle === "host")
            return `${userName}@${hostText.length > 0 ? hostText : "hyprland"}`;
        if (cfg.greetingStyle === "minimal")
            return timeGreeting;
        return `${timeGreeting}, ${userName}`;
    }

    readonly property string timeText: {
        const fmt = Config.clock.use24Hour
            ? (root.cfg.showSeconds ? "HH:mm:ss" : "HH:mm")
            : (root.cfg.showSeconds ? "h:mm:ss AP" : "h:mm AP");
        return Qt.formatDateTime(clock.date, fmt);
    }
    readonly property string dateText: Qt.formatDateTime(clock.date, "dddd, MMMM d")

    // Battery
    readonly property var bat: UPower.displayDevice
    readonly property bool hasBat: bat !== null && bat.ready && bat.isPresent
    readonly property int batPct: hasBat ? Math.max(0, Math.min(100, Math.round(bat.percentage * 100))) : 0
    readonly property bool batCharging: hasBat && (bat.state === UPowerDeviceState.Charging || bat.state === UPowerDeviceState.PendingCharge)
    readonly property bool batFull: hasBat && bat.state === UPowerDeviceState.FullyCharged

    // Power Profile
    readonly property int powerProfile: PowerProfiles.profile
    readonly property string powerProfileLabel: {
        if (powerProfile === PowerProfile.Performance) return "Performance";
        if (powerProfile === PowerProfile.PowerSaver) return "Power Saver";
        return "Balanced";
    }
    readonly property string powerProfileGlyph: {
        if (powerProfile === PowerProfile.Performance) return "\uf135";
        if (powerProfile === PowerProfile.PowerSaver) return "\uf06c";
        return "\uf24e";
    }
    readonly property color powerProfileColor: {
        if (powerProfile === PowerProfile.Performance) return Theme.warning;
        if (powerProfile === PowerProfile.PowerSaver) return Theme.success;
        return Theme.accentAlt;
    }

    function cyclePowerProfile(): void {
        if (powerProfile === PowerProfile.PowerSaver) {
            PowerProfiles.profile = PowerProfile.Balanced;
        } else if (powerProfile === PowerProfile.Balanced) {
            PowerProfiles.profile = PowerProfiles.hasPerformanceProfile
                ? PowerProfile.Performance
                : PowerProfile.PowerSaver;
        } else {
            PowerProfiles.profile = PowerProfile.PowerSaver;
        }
    }

    readonly property string batTimeText: {
        if (!hasBat) return "";
        if (batCharging && bat.timeToFull > 0)
            return ShellUtils.formatDuration(bat.timeToFull);
        if (!batCharging && !batFull && bat.timeToEmpty > 0)
            return ShellUtils.formatDuration(bat.timeToEmpty);
        return "";
    }

    function updateUptime(raw: string): void {
        const secs = parseFloat(raw.trim().split(/\s+/)[0]);
        if (isNaN(secs) || secs < 0)
            return;
        const totalMin = Math.floor(secs / 60);
        const days = Math.floor(totalMin / 1440);
        const hrs = Math.floor((totalMin % 1440) / 60);
        const mins = totalMin % 60;
        if (days > 0)
            uptimeText = `${days}d ${hrs}h`;
        else if (hrs > 0)
            uptimeText = `${hrs}h ${mins}m`;
        else
            uptimeText = `${mins}m`;
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        printErrors: false
        onLoaded: root.updateUptime(text())
    }

    FileView {
        id: hostnameFile
        path: "/etc/hostname"
        printErrors: false
        onLoaded: root.hostText = text().trim()
    }

    onVisibleChanged: {
        if (visible)
            uptimeFile.reload();
    }

    Timer {
        interval: 60000
        repeat: true
        running: root.visible
        onTriggered: uptimeFile.reload()
    }

    component HeroPill: Rectangle {
        id: pillRoot
        property string glyph: ""
        property string text: ""
        property color iconColor: Theme.accentAlt
        property color labelColor: Theme.textPrimary
        property bool highlighted: false
        property real iconRotation: 0
        signal clicked()

        readonly property bool hovered: pillMouse.containsMouse && root.fx
        readonly property bool pressed: pillMouse.pressed

        radius: height / 2
        color: highlighted ? Theme.accentSoft : (hovered ? Theme.surfaceCardHover : Theme.surfaceElevated)
        border.width: 0
        implicitWidth: pillRow.implicitWidth + 18
        implicitHeight: 32
        scale: pressed ? 0.93 : (hovered ? 1.035 : 1.0)

        Behavior on scale {
            NumberAnimation {
                duration: pillRoot.pressed ? Theme.animFast : Theme.animNormal
                easing.type: pillRoot.pressed ? Easing.OutQuad : Easing.OutBack
                easing.overshoot: Theme.animSpringOvershoot
            }
        }
        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        Behavior on implicitWidth { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: pillRoot.border.width
            radius: Math.max(0, parent.radius - pillRoot.border.width)
            color: Theme.accent
            opacity: pillRoot.hovered && !pillRoot.pressed ? 0.08 : 0.0

            Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        }

        RowLayout {
            id: pillRow
            anchors.centerIn: parent
            spacing: 6

            StyledText {
                visible: pillRoot.glyph.length > 0
                text: pillRoot.glyph
                mono: true
                font.pixelSize: 12
                color: pillRoot.hovered ? Theme.accent : pillRoot.iconColor
                scale: pillRoot.hovered ? 1.08 : 1.0
                rotation: pillRoot.iconRotation

                Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }
                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                Behavior on rotation {
                    NumberAnimation {
                        duration: Theme.animationsOn ? 360 : 0
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.2
                    }
                }
            }

            StyledText {
                text: pillRoot.text
                mono: true
                font.pixelSize: 12
                font.weight: Font.Medium
                color: pillRoot.highlighted || pillRoot.hovered ? Theme.textPrimary : pillRoot.labelColor

                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
            }
        }

        MouseArea {
            id: pillMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pillRoot.clicked()
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceLg

            // Left: Greeting + Interactive Clock + Date
            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                spacing: Theme.spaceXs

                StyledText {
                    visible: root.cfg.showGreeting
                    text: root.greetingText
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: root.cardHovered ? Theme.accentAlt : Theme.accent

                    transform: Translate {
                        x: root.cardHovered ? 3 : 0
                        Behavior on x { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }
                    }
                    Behavior on color { ColorAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuad } }
                }

                Item {
                    implicitWidth: clockLabel.implicitWidth
                    implicitHeight: clockLabel.implicitHeight

                    StyledText {
                        id: clockLabel
                        text: root.timeText
                        mono: root.cfg.clockMono
                        font.pixelSize: root.cfg.clockSize
                        font.weight: Font.Bold
                        color: clockMouse.containsMouse && root.fx ? Theme.accent : Theme.textPrimary
                        scale: clockMouse.pressed ? 0.94 : (clockMouse.containsMouse && root.fx ? 1.04 : 1.0)
                        transformOrigin: Item.Left

                        Behavior on scale {
                            NumberAnimation {
                                duration: clockMouse.pressed ? Theme.animFast : Theme.animNormal
                                easing.type: clockMouse.pressed ? Easing.OutQuad : Easing.OutBack
                                easing.overshoot: Theme.animSpringOvershoot
                            }
                        }
                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }

                    MouseArea {
                        id: clockMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Config.dashboard.showSeconds = !Config.dashboard.showSeconds
                    }
                }

                StyledText {
                    visible: root.cfg.showDate
                    text: root.dateText
                    font.pixelSize: 13
                    color: Theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }

            // Right: Interactive status & quick-toggle pills + Theme & Settings
            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    spacing: Theme.spaceSm

                    HeroPill {
                        visible: root.cfg.showPowerProfile
                        glyph: root.powerProfileGlyph
                        iconColor: root.powerProfileColor
                        text: root.powerProfileLabel
                        onClicked: root.cyclePowerProfile()
                    }

                    HeroPill {
                        visible: root.cfg.showUptime && root.uptimeText.length > 0
                        glyph: "\uf017"
                        iconColor: Theme.accentAlt
                        iconRotation: root.uptimeSpin
                        text: `up ${root.uptimeText}`
                        onClicked: {
                            root.uptimeSpin += 360;
                            uptimeFile.reload();
                        }
                    }

                    HeroPill {
                        visible: root.cfg.showBattery && root.hasBat
                        glyph: ShellUtils.batteryIconGlyph(root.batPct, root.batCharging)
                        iconColor: root.batCharging ? Theme.success : (root.batPct <= Config.battery.lowThreshold ? Theme.warning : Theme.accent)
                        text: root.showBatteryTime && root.batTimeText.length > 0 ? root.batTimeText : `${root.batPct}%`
                        onClicked: {
                            if (root.batTimeText.length > 0)
                                root.showBatteryTime = !root.showBatteryTime;
                        }
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    spacing: Theme.spaceSm

                    ShellButton {
                        visible: root.cfg.showThemeChip
                        label: Theme.preset.name
                        iconGlyph: "\uf1fc"
                        onClicked: {
                            ShellState.closeDashboard();
                            ShellState.openSettings("themes");
                        }
                    }

                    ShellButton {
                        visible: root.cfg.showSettingsButton
                        label: "Settings"
                        iconGlyph: "\uf013"
                        onClicked: {
                            ShellState.closeDashboard();
                            ShellState.openSettings("");
                        }
                    }
                }
            }
        }
    }
}

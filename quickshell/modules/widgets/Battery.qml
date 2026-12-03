pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../../core"
import "../../core/ShellUtils.js" as ShellUtils
import "../../components"

TopBarPill {
    id: root

    readonly property var cfg: Config.battery
    readonly property var dev: UPower.displayDevice
    readonly property bool ready: dev !== null && dev.ready && dev.isPresent
    readonly property int pct: ready ? Math.max(0, Math.min(100, Math.round(dev.percentage * 100))) : 0
    readonly property int devState: ready ? dev.state : UPowerDeviceState.Unknown
    readonly property bool isCharging: devState === UPowerDeviceState.Charging || devState === UPowerDeviceState.PendingCharge
    readonly property bool isFull: devState === UPowerDeviceState.FullyCharged
    readonly property bool isLow: !isCharging && !isFull && pct <= cfg.lowThreshold

    property bool showTime: false

    readonly property color iconColor: {
        if (isCharging || isFull)
            return Theme.success;
        if (pct <= 10 && !isCharging)
            return Theme.danger;
        if (isLow)
            return Theme.warning;
        return Theme.accentAlt;
    }

    readonly property string timeText: {
        if (!ready)
            return "";
        if (isCharging && dev.timeToFull > 0)
            return ShellUtils.formatDuration(dev.timeToFull);
        if (!isCharging && !isFull && dev.timeToEmpty > 0)
            return ShellUtils.formatDuration(dev.timeToEmpty);
        return "";
    }

    readonly property string displayText: (showTime && timeText.length > 0) ? timeText : `${pct}%`

    visible: ready
    showContainer: cfg.showContainer
    fontSize: cfg.fontSize

    onClicked: ev => {
        if (ev.button === Qt.RightButton)
            ShellState.openSettings("battery");
        else if (root.timeText.length > 0)
            root.showTime = !root.showTime;
    }

    StyledText {
        text: ShellUtils.batteryIconGlyph(root.pct, root.isCharging)
        mono: true
        font.pixelSize: root.cfg.fontSize + 1
        color: root.iconColor
        Layout.alignment: Qt.AlignVCenter
    }

    StyledText {
        visible: root.cfg.showPercentage
        text: root.displayText
        mono: true
        font.pixelSize: root.cfg.fontSize
        font.weight: Font.DemiBold
        color: root.isLow ? root.iconColor : Theme.textPrimary
        Layout.alignment: Qt.AlignVCenter
    }
}

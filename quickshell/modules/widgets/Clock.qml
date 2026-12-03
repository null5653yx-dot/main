pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../core"
import "../../components"

TopBarPill {
    id: root

    readonly property var cfg: Config.clock
    property bool dateMode: false

    SystemClock {
        id: sysClock
        precision: root.cfg.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    readonly property string timeString: {
        const fmt = root.cfg.use24Hour
            ? (root.cfg.showSeconds ? "HH:mm:ss" : "HH:mm")
            : (root.cfg.showSeconds ? "h:mm:ss AP" : "h:mm AP");
        return Qt.formatDateTime(sysClock.date, fmt);
    }

    readonly property string dateString: {
        switch (root.cfg.dateFormat) {
        case "full":
            return Qt.formatDateTime(sysClock.date, "dddd, MMMM d");
        case "numeric":
            return Qt.formatDateTime(sysClock.date, "dd/MM/yyyy");
        case "iso":
            return Qt.formatDateTime(sysClock.date, "yyyy-MM-dd");
        case "short":
        default:
            return Qt.formatDateTime(sysClock.date, "ddd, MMM d");
        }
    }

    showContainer: cfg.showContainer
    fontSize: cfg.fontSize

    onClicked: ev => {
        if (ev.button === Qt.RightButton)
            ShellState.openSettings("clock");
        else
            root.dateMode = !root.dateMode;
    }

    StyledText {
        text: root.dateMode ? root.dateString : root.timeString
        mono: root.cfg.useMonoFont
        font.pixelSize: root.cfg.fontSize
        font.weight: Font.DemiBold
        color: root.dateMode ? Theme.accent : Theme.textPrimary
    }
}

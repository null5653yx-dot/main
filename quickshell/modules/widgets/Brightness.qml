pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../core"
import "../../components"

TopBarPill {
    id: root

    readonly property var cfg: Config.brightness
    readonly property int pct: BrightnessService.percent

    visible: BrightnessService.ready
    showContainer: cfg.showContainer
    fontSize: cfg.fontSize
    wheelEnabled: cfg.scrollToAdjust

    onClicked: ev => {
        if (ev.button === Qt.RightButton)
            ShellState.openSettings("brightness");
    }

    onWheeled: wheel => {
        if (!root.cfg.scrollToAdjust)
            return;
        const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
        if (delta === 0)
            return;
        const dir = delta > 0 ? 1 : -1;
        BrightnessService.stepPercent(dir * root.cfg.scrollStep);
        wheel.accepted = true;
    }

    StyledText {
        text: "\uf185"
        mono: true
        font.pixelSize: root.cfg.fontSize + 1
        color: Theme.accentAlt
        Layout.alignment: Qt.AlignVCenter
    }

    StyledText {
        visible: root.cfg.showPercentage
        text: `${root.pct}%`
        mono: true
        font.pixelSize: root.cfg.fontSize
        font.weight: Font.DemiBold
        color: Theme.textPrimary
        Layout.alignment: Qt.AlignVCenter
    }
}

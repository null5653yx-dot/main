pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../core"
import "../../core/ShellUtils.js" as ShellUtils
import "../../components"

TopBarPill {
    id: root

    readonly property var cfg: Config.volume
    readonly property int pct: AudioService.percent
    readonly property bool isMuted: AudioService.muted

    showContainer: cfg.showContainer
    fontSize: cfg.fontSize
    wheelEnabled: cfg.scrollToAdjust

    onClicked: ev => {
        if (ev.button === Qt.RightButton)
            ShellState.openSettings("volume");
        else if (root.cfg.clickToMute)
            AudioService.toggleMute();
    }

    onWheeled: wheel => {
        if (!root.cfg.scrollToAdjust)
            return;
        const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
        if (delta === 0)
            return;
        const dir = delta > 0 ? 1 : -1;
        AudioService.stepPercent(dir * root.cfg.scrollStep);
        wheel.accepted = true;
    }

    StyledText {
        text: ShellUtils.volumeIconGlyph(root.pct, root.isMuted)
        mono: true
        font.pixelSize: root.cfg.fontSize + 1
        color: root.isMuted ? Theme.textMuted : Theme.accent
        Layout.alignment: Qt.AlignVCenter
    }

    StyledText {
        visible: root.cfg.showPercentage
        text: root.isMuted ? "Muted" : `${root.pct}%`
        mono: true
        font.pixelSize: root.cfg.fontSize
        font.weight: Font.DemiBold
        color: root.isMuted ? Theme.textMuted : Theme.textPrimary
        Layout.alignment: Qt.AlignVCenter
    }
}

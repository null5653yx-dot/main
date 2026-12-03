pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "../../core"
import "../../components"

Item {
    id: root

    readonly property var cfg: Config.workspaces
    readonly property int focusedId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
    readonly property string focusedName: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.name : "1"

    property bool _wheelCooldown: false

    Timer {
        id: wheelCooldownTimer
        interval: 120
        repeat: false
        onTriggered: root._wheelCooldown = false
    }

    function handleWheel(wheel: var): void {
        if (!root.cfg.scrollToSwitch)
            return;
        wheel.accepted = true;
        if (root._wheelCooldown)
            return;
        const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
        if (delta === 0)
            return;
        root._wheelCooldown = true;
        wheelCooldownTimer.restart();

        const forward = delta < 0;
        if (root.cfg.mode === "fixed") {
            const normalEntries = root.workspaceEntries.filter(w => !w.special);
            if (normalEntries.length === 0)
                return;
            let idx = normalEntries.findIndex(w => w.id === root.focusedId);
            if (idx < 0)
                idx = 0;
            const nextIdx = Math.max(0, Math.min(normalEntries.length - 1, idx + (forward ? 1 : -1)));
            if (nextIdx !== idx)
                HyprlandBridge.focusWorkspace(normalEntries[nextIdx].target);
            return;
        }

        // Dynamic mode: cycle existing workspaces if >1 open, otherwise allow stepping to next workspace
        const normalCount = root.workspaceEntries.filter(w => !w.special).length;
        if (normalCount > 1) {
            HyprlandBridge.focusWorkspace(forward ? "e+1" : "e-1");
        } else {
            HyprlandBridge.focusWorkspace(forward ? "r+1" : "r-1");
        }
    }

    function formatLabel(wsId: int, wsName: string): string {
        if (cfg.labelType === "none")
            return "";
        if (wsId < 0)
            return wsName.replace("special:", "S:");

        if (cfg.labelType === "roman") {
            const romans = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X",
                "XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX"];
            return wsId >= 1 && wsId < romans.length ? romans[wsId] : String(wsId);
        }
        if (cfg.labelType === "kanji") {
            const kanji = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十"];
            return wsId >= 1 && wsId < kanji.length ? kanji[wsId] : String(wsId);
        }
        return String(wsId);
    }

    readonly property var workspaceEntries: {
        const liveList = Hyprland.workspaces ? Hyprland.workspaces.values : [];
        const mon = Hyprland.focusedMonitor;
        const activeSpecial = mon && mon.lastIpcObject && mon.lastIpcObject.specialWorkspace
            ? String(mon.lastIpcObject.specialWorkspace.name || "")
            : "";
        const byId = {};
        const specials = [];

        for (let i = 0; i < liveList.length; i++) {
            const ws = liveList[i];
            if (!ws) continue;
            const isSpecial = ws.id < 0 || (ws.name && ws.name.startsWith("special:"));
            const winCount = ws.toplevels && ws.toplevels.values
                ? ws.toplevels.values.length
                : (ws.lastIpcObject && ws.lastIpcObject.windows ? ws.lastIpcObject.windows : 0);

            const info = {
                id: ws.id,
                name: ws.name || String(ws.id),
                target: isSpecial ? ws.name : ws.id,
                active: isSpecial
                    ? (ws.focused || (activeSpecial.length > 0 && activeSpecial === ws.name))
                    : (ws.focused || ws.id === root.focusedId),
                occupied: winCount > 0,
                urgent: Boolean(ws.urgent),
                special: isSpecial
            };

            if (isSpecial) {
                if (root.cfg.showSpecial)
                    specials.push(info);
            } else {
                byId[ws.id] = info;
            }
        }

        const result = [];

        if (root.cfg.mode === "fixed") {
            const count = Math.max(1, Math.min(12, root.cfg.fixedCount));
            for (let id = 1; id <= count; id++) {
                if (byId[id]) {
                    result.push(byId[id]);
                } else {
                    result.push({
                        id: id,
                        name: String(id),
                        target: id,
                        active: id === root.focusedId,
                        occupied: false,
                        urgent: false,
                        special: false
                    });
                }
            }
            // Include any extra occupied/active workspaces above fixedCount so nothing disappears
            const extraIds = Object.keys(byId).map(Number).filter(id => id > count).sort((a, b) => a - b);
            for (let j = 0; j < extraIds.length; j++) {
                const extra = byId[extraIds[j]];
                if (extra.active || extra.occupied || extra.urgent)
                    result.push(extra);
            }
        } else {
            const ids = Object.keys(byId).map(Number).sort((a, b) => a - b);
            for (let j = 0; j < ids.length; j++) {
                const item = byId[ids[j]];
                if (item.active || item.occupied || item.urgent)
                    result.push(item);
            }
            if (result.length === 0) {
                result.push({
                    id: root.focusedId,
                    name: root.focusedName,
                    target: root.focusedId,
                    active: true,
                    occupied: false,
                    urgent: false,
                    special: false
                });
            }
        }

        for (let k = 0; k < specials.length; k++)
            result.push(specials[k]);

        return result;
    }

    implicitWidth: container.implicitWidth
    implicitHeight: container.implicitHeight

    ScriptModel {
        id: wsModel
        objectProp: "id"
        values: root.workspaceEntries
    }

    Rectangle {
        id: container
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: row.implicitWidth + (root.cfg.showContainer ? 16 + Theme.borderWidth * 2 : 8)
        implicitHeight: Math.max(root.cfg.itemSize + 6, 26) + (root.cfg.showContainer ? Theme.borderWidth * 2 : 0)
        radius: height / 2
        clip: true
        border.width: root.cfg.showContainer ? Theme.borderWidth : 0
        border.color: Theme.withAlpha(Theme.borderSubtle, 0.7)
        color: Theme.withAlpha(Theme.surfaceElevated, root.cfg.showContainer ? 0.55 : 0.0)

        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onClicked: ev => {
                if (ev.button === Qt.RightButton)
                    ShellState.openSettings("workspaces");
            }
            onWheel: wheel => root.handleWheel(wheel)
        }

        RowLayout {
            id: row
            anchors.left: parent.left
            anchors.leftMargin: root.cfg.showContainer ? (8 + Theme.borderWidth) : 4
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.cfg.spacing

            Repeater {
                model: wsModel

                delegate: Item {
                    id: wsItem
                    required property var modelData

                    readonly property bool isActive: modelData.active
                    readonly property bool isOccupied: modelData.occupied
                    readonly property bool isUrgent: modelData.urgent
                    readonly property bool hovered: itemMouse.containsMouse
                    readonly property string style: root.cfg.style
                    readonly property string labelText: root.formatLabel(modelData.id, modelData.name)
                    readonly property bool hasLabel: labelText.length > 0 && style !== "lines"

                    readonly property real baseSize: root.cfg.itemSize
                    readonly property real stretch: root.cfg.activeScale

                    Layout.alignment: Qt.AlignVCenter

                    implicitWidth: {
                        if (style === "lines")
                            return isActive ? 10 : 8;
                        if (style === "dots") {
                            const dotBase = Math.max(8, Math.round(baseSize * 0.42));
                            if (hasLabel)
                                return Math.round(Math.max(baseSize, labelMetric.implicitWidth + 14) * (isActive ? Math.max(1.0, stretch * 0.72) : 1.0));
                            return isActive ? Math.round(dotBase * stretch * 1.15) : dotBase;
                        }
                        if (style === "underline")
                            return Math.max(baseSize, labelMetric.implicitWidth + 14);
                        if (style === "blocks")
                            return hasLabel ? Math.max(baseSize, labelMetric.implicitWidth + 14) : baseSize;
                        // "pills"
                        if (hasLabel) {
                            const w = Math.max(baseSize + 4, labelMetric.implicitWidth + 16);
                            return isActive ? Math.round(w * Math.max(1.0, stretch * 0.78)) : w;
                        }
                        const pillBase = Math.max(12, Math.round(baseSize * 0.65));
                        return isActive ? Math.round(pillBase * stretch) : pillBase;
                    }

                    implicitHeight: {
                        if (style === "dots" && !hasLabel)
                            return Math.max(8, Math.round(baseSize * 0.42));
                        if (style === "pills" && !hasLabel)
                            return Math.max(10, Math.round(baseSize * 0.52));
                        return baseSize;
                    }

                    scale: itemMouse.pressed ? 0.91 : (itemMouse.containsMouse ? 1.06 : (_entered ? 1.0 : 0.72))
                    opacity: _entered ? 1.0 : 0.0

                    property bool _entered: false
                    Component.onCompleted: Qt.callLater(() => _entered = true)

                    Behavior on implicitWidth {
                        NumberAnimation {
                            duration: Theme.animationsOn ? 200 : 0
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on implicitHeight {
                        NumberAnimation {
                            duration: Theme.animationsOn ? 180 : 0
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animationsOn ? (itemMouse.pressed ? 75 : 180) : 0
                            easing.type: itemMouse.pressed ? Easing.OutQuad : Easing.OutBack
                            easing.overshoot: 1.15
                        }
                    }
                    Behavior on opacity { NumberAnimation { duration: Theme.animationsOn ? 160 : 0; easing.type: Easing.OutQuad } }

                    // Hidden text metric for consistent sizing
                    StyledText {
                        id: labelMetric
                        visible: false
                        text: wsItem.labelText
                        mono: true
                        font.pixelSize: Math.max(10, Math.round(wsItem.baseSize * 0.48))
                        font.weight: Font.DemiBold
                    }

                    // 1. PILLS / DOTS / BLOCKS background shape
                    Rectangle {
                        visible: wsItem.style !== "lines" && wsItem.style !== "underline"
                        anchors.fill: parent
                        radius: {
                            if (wsItem.style === "blocks") return Theme.radiusXs;
                            return height / 2;
                        }
                        color: {
                            if (wsItem.isUrgent) return Theme.danger;
                            if (wsItem.isActive) return Theme.accent;
                            if (wsItem.hovered) return Theme.withAlpha(Theme.textPrimary, wsItem.isOccupied ? 0.36 : 0.26);
                            if (wsItem.isOccupied) return Theme.withAlpha(Theme.textSecondary, 0.24);
                            return Theme.withAlpha(Theme.textMuted, 0.16);
                        }

                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }

                    // 2. VERTICAL LINES indicator
                    Rectangle {
                        visible: wsItem.style === "lines"
                        anchors.centerIn: parent
                        width: wsItem.isActive ? 4 : 3
                        height: {
                            const maxH = Math.max(14, wsItem.baseSize - 2);
                            if (wsItem.isActive) return maxH;
                            if (wsItem.isOccupied) return Math.round(maxH * 0.62);
                            return Math.round(maxH * 0.36);
                        }
                        radius: width / 2
                        color: {
                            if (wsItem.isUrgent) return Theme.danger;
                            if (wsItem.isActive) return Theme.accent;
                            if (wsItem.hovered) return Theme.textPrimary;
                            if (wsItem.isOccupied) return Theme.textSecondary;
                            return Theme.withAlpha(Theme.textMuted, 0.45);
                        }

                        Behavior on height { NumberAnimation { duration: Theme.animationsOn ? 180 : 0; easing.type: Easing.OutCubic } }
                        Behavior on width { NumberAnimation { duration: Theme.animationsOn ? 150 : 0; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }

                    // 3. UNDERLINE style background + animated bottom bar
                    Rectangle {
                        visible: wsItem.style === "underline"
                        anchors.fill: parent
                        radius: Theme.radiusXs
                        color: Theme.withAlpha(Theme.textPrimary, wsItem.hovered ? 0.10 : 0.0)

                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 3
                            radius: 1.5
                            width: wsItem.isActive
                                ? Math.round(parent.width * 0.72)
                                : (wsItem.isOccupied ? 6 : 0)
                            color: wsItem.isUrgent ? Theme.danger : (wsItem.isActive ? Theme.accent : Theme.textSecondary)

                            Behavior on width { NumberAnimation { duration: Theme.animationsOn ? 180 : 0; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                        }
                    }

                    // Label text (when enabled & style !== "lines")
                    StyledText {
                        visible: wsItem.hasLabel
                        anchors.centerIn: parent
                        text: wsItem.labelText
                        mono: true
                        font.pixelSize: Math.max(10, Math.round(wsItem.baseSize * 0.48))
                        font.weight: wsItem.isActive ? Font.Bold : Font.Medium
                        color: {
                            if (wsItem.style === "underline") {
                                if (wsItem.isUrgent) return Theme.danger;
                                if (wsItem.isActive) return Theme.accent;
                                return wsItem.isOccupied ? Theme.textPrimary : Theme.textMuted;
                            }
                            if (wsItem.isActive || wsItem.isUrgent)
                                return Theme.textOnAccent;
                            return wsItem.isOccupied ? Theme.textPrimary : Theme.textMuted;
                        }

                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }

                    // Optional subtle occupied dot when inactive & label is shown
                    Rectangle {
                        readonly property bool shown: root.cfg.showOccupiedDot && !wsItem.isActive && wsItem.isOccupied && wsItem.hasLabel && wsItem.style !== "underline"
                        visible: opacity > 0.01
                        opacity: shown ? 1.0 : 0.0
                        scale: shown ? 1.0 : 0.4
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: 2
                        anchors.rightMargin: 2
                        width: 4
                        height: 4
                        radius: 2
                        color: Theme.accent

                        Behavior on opacity { NumberAnimation { duration: Theme.animationsOn ? 140 : 0; easing.type: Easing.OutQuad } }
                        Behavior on scale { NumberAnimation { duration: Theme.animationsOn ? 160 : 0; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                    }

                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ev => {
                            if (ev.button === Qt.RightButton)
                                ShellState.openSettings("workspaces");
                            else
                                HyprlandBridge.focusWorkspace(wsItem.modelData.target);
                        }
                        onWheel: wheel => root.handleWheel(wheel)
                    }
                }
            }
        }
    }
}

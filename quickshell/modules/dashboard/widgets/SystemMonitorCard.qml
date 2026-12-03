pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../../core"
import "../../../components"

ShellCard {
    id: root

    readonly property var cfg: Config.dashboard
    readonly property bool fx: cfg.hoverEffects

    property int cpuPercent: 0
    property int ramPercent: 0
    property real ramUsedGb: 0
    property real ramTotalGb: 0
    property int diskPercent: 0
    property real diskUsedGb: 0
    property real diskTotalGb: 0
    property int tempC: 0

    property string tempPath: "/sys/class/thermal/thermal_zone5/temp"
    property real _prevTotal: 0
    property real _prevIdle: 0

    readonly property color tempColor: {
        if (tempC >= 82)
            return Theme.danger;
        if (tempC >= 65)
            return Theme.warning;
        return Theme.success;
    }

    function refresh(): void {
        statFile.reload();
        memFile.reload();
        tempFile.reload();
        if (!diskProc.running)
            diskProc.exec(["df", "-kP", "/"]);
    }

    function parseCpu(raw: string): void {
        if (!root.visible)
            return;
        const line = raw.split("\n")[0] || "";
        const parts = line.trim().split(/\s+/);
        if (parts.length < 5 || parts[0] !== "cpu")
            return;

        let total = 0;
        for (let i = 1; i < parts.length; i++) {
            const n = parseFloat(parts[i]);
            if (!isNaN(n))
                total += n;
        }
        const idle = (parseFloat(parts[4]) || 0) + (parseFloat(parts[5]) || 0);

        if (_prevTotal > 0 && total > _prevTotal) {
            const dTotal = total - _prevTotal;
            const dIdle = Math.max(0, idle - _prevIdle);
            cpuPercent = Math.max(0, Math.min(100, Math.round(((dTotal - dIdle) / dTotal) * 100)));
        } else if (_prevTotal === 0 && root.visible) {
            cpuPrimeTimer.restart();
        }
        _prevTotal = total;
        _prevIdle = idle;
    }

    function parseMem(raw: string): void {
        let totalKb = 0;
        let availKb = 0;
        const lines = raw.split("\n");
        for (let i = 0; i < lines.length; i++) {
            const l = lines[i];
            if (l.startsWith("MemTotal:"))
                totalKb = parseInt(l.replace(/\D+/g, ""), 10) || 0;
            else if (l.startsWith("MemAvailable:"))
                availKb = parseInt(l.replace(/\D+/g, ""), 10) || 0;
            if (totalKb > 0 && availKb > 0)
                break;
        }
        if (totalKb <= 0)
            return;
        const usedKb = Math.max(0, totalKb - availKb);
        ramTotalGb = totalKb / 1048576.0;
        ramUsedGb = usedKb / 1048576.0;
        ramPercent = Math.max(0, Math.min(100, Math.round((usedKb / totalKb) * 100)));
    }

    function parseTemp(raw: string): void {
        const milli = parseInt(raw.trim(), 10);
        if (!isNaN(milli) && milli > 0)
            tempC = Math.round(milli / 1000);
    }

    function parseDisk(raw: string): void {
        const lines = raw.trim().split("\n");
        if (lines.length < 2)
            return;
        const cols = lines[1].trim().split(/\s+/);
        if (cols.length < 5)
            return;
        const totalKb = parseInt(cols[1], 10) || 0;
        const usedKb = parseInt(cols[2], 10) || 0;
        if (totalKb <= 0)
            return;
        diskTotalGb = totalKb / 1048576.0;
        diskUsedGb = usedKb / 1048576.0;
        diskPercent = Math.max(0, Math.min(100, Math.round((usedKb / totalKb) * 100)));
    }

    onVisibleChanged: {
        if (visible) {
            Qt.callLater(refresh);
        } else {
            _prevTotal = 0;
            _prevIdle = 0;
            cpuPrimeTimer.stop();
        }
    }

    Timer {
        id: cpuPrimeTimer
        interval: 250
        repeat: false
        onTriggered: {
            if (root.visible)
                statFile.reload();
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.visible
        onTriggered: root.refresh()
    }

    Process {
        id: thermalProbe
        command: ["sh", "-c", "for target in x86_pkg_temp k10temp coretemp TCPU cpu_thermal; do for t in /sys/class/thermal/thermal_zone*/type; do [ \"$(cat \"$t\" 2>/dev/null)\" = \"$target\" ] && { echo \"${t%/type}/temp\"; exit 0; }; done; done"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const found = text.trim();
                if (found.length > 0)
                    root.tempPath = found;
            }
        }
    }

    Process {
        id: diskProc
        stdout: StdioCollector {
            onStreamFinished: root.parseDisk(text)
        }
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        printErrors: false
        onLoaded: root.parseCpu(text())
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        printErrors: false
        onLoaded: root.parseMem(text())
    }

    FileView {
        id: tempFile
        path: root.tempPath
        printErrors: false
        onLoaded: root.parseTemp(text())
    }

    visible: cfg.showSystemCard
    title: "System Monitor"
    hoverLift: true
    hoverEnabled: fx

    component MetricRow: ColumnLayout {
        id: metricRoot
        property string glyph: ""
        property string label: ""
        property string valueText: ""
        property real value: 0
        property color accentColor: Theme.accent
        property color accentColorEnd: Theme.accentAlt

        Layout.fillWidth: true
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: metricRoot.glyph
                mono: true
                font.pixelSize: 13
                color: metricRoot.accentColor
            }

            StyledText {
                text: metricRoot.label
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.textSecondary
                Layout.fillWidth: true
            }

            StyledText {
                text: metricRoot.valueText
                mono: true
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Theme.textPrimary
            }
        }

        CapsuleBar {
            Layout.fillWidth: true
            from: 0
            to: 100
            value: Math.max(0, Math.min(100, metricRoot.value))
            interactive: false
            hoverEffects: false
            barHeight: 36
            fillInset: 4
            accentColor: metricRoot.accentColor
            accentColorEnd: metricRoot.accentColorEnd
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Theme.spaceMd

        MetricRow {
            glyph: "\uf2db"
            label: "CPU"
            valueText: `${root.cpuPercent}%`
            value: root.cpuPercent
            accentColor: Theme.accent
            accentColorEnd: Theme.accentAlt
        }

        MetricRow {
            glyph: "\uefc5"
            label: "Memory"
            valueText: root.ramTotalGb > 0
                ? `${root.ramUsedGb.toFixed(1)} / ${root.ramTotalGb.toFixed(0)} GB (${root.ramPercent}%)`
                : `${root.ramPercent}%`
            value: root.ramPercent
            accentColor: Theme.accentAlt
            accentColorEnd: Theme.accent
        }

        MetricRow {
            glyph: "\uf0a0"
            label: "Disk (/)"
            valueText: root.diskTotalGb > 0
                ? `${root.diskUsedGb.toFixed(0)} / ${root.diskTotalGb.toFixed(0)} GB (${root.diskPercent}%)`
                : `${root.diskPercent}%`
            value: root.diskPercent
            accentColor: Theme.accent
            accentColorEnd: Theme.accentAlt
        }

        MetricRow {
            glyph: "\uf2c9"
            label: "CPU Temp"
            valueText: `${root.tempC}°C`
            value: root.tempC
            accentColor: root.tempColor
            accentColorEnd: root.tempColor
        }
    }
}

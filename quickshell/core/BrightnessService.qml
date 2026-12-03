pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "."

Singleton {
    id: root

    property string devicePath: "/sys/class/backlight/intel_backlight"
    property bool _fallbackProbed: false
    property int maxBrightness: 0
    property int rawBrightness: 0
    readonly property bool ready: maxBrightness > 0
    readonly property int percent: ready
        ? Math.max(0, Math.min(100, Math.round((rawBrightness / maxBrightness) * 100)))
        : 0

    signal osdEvent(int percent)

    property bool _primed: false
    property bool _currentLoaded: false
    property int _lastPercent: -1
    property int _pendingPercent: -1
    property bool _selfWriting: false

    function _flushPending(): void {
        if (brightnessProc.running || _pendingPercent < 0)
            return;
        const target = _pendingPercent;
        _pendingPercent = -1;
        _selfWriting = true;
        selfWriteResetTimer.stop();
        brightnessProc.exec(["brightnessctl", "-q", "set", `${target}%`]);
    }

    function setPercent(pct: int): void {
        if (!ready)
            return;
        const minFloor = Math.max(1, Math.min(20, Config.brightness.minBrightness));
        const clamped = Math.max(minFloor, Math.min(100, Math.round(pct)));
        rawBrightness = Math.round((clamped / 100.0) * maxBrightness);
        if (_primed && clamped !== _lastPercent) {
            _lastPercent = clamped;
            osdEvent(clamped);
        }
        _pendingPercent = clamped;
        _flushPending();
    }

    function stepPercent(delta: int): void {
        setPercent(percent + delta);
    }

    Process {
        id: brightnessProc
        onExited: {
            if (root._pendingPercent >= 0)
                root._flushPending();
            else
                selfWriteResetTimer.restart();
        }
    }

    Timer {
        id: selfWriteResetTimer
        interval: 120
        repeat: false
        onTriggered: {
            if (!brightnessProc.running && root._pendingPercent < 0) {
                currentView.reload();
                selfWriteFallbackTimer.restart();
            } else {
                root._selfWriting = false;
            }
        }
    }

    Timer {
        id: selfWriteFallbackTimer
        interval: 250
        repeat: false
        onTriggered: root._selfWriting = false
    }

    Process {
        id: probeProc
        command: ["sh", "-c", "ls -d /sys/class/backlight/* 2>/dev/null | head -n 1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = text.trim();
                if (found.length > 0 && found !== root.devicePath)
                    root.devicePath = found;
            }
        }
    }

    FileView {
        id: maxView
        path: `${root.devicePath}/max_brightness`
        printErrors: false
        onLoaded: {
            const val = parseInt(text().trim(), 10);
            if (!isNaN(val) && val > 0) {
                root.maxBrightness = val;
                if (!root._primed && root._currentLoaded) {
                    root._lastPercent = root.percent;
                    root._primed = true;
                }
            }
        }
        onLoadFailed: {
            if (!root._fallbackProbed) {
                root._fallbackProbed = true;
                probeProc.running = true;
            }
        }
    }

    FileView {
        id: currentView
        path: `${root.devicePath}/brightness`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const val = parseInt(text().trim(), 10);
            if (isNaN(val) || val < 0)
                return;
            // Ignore intermediate sysfs reads while our own brightnessctl queue is still active
            if (brightnessProc.running || root._pendingPercent >= 0)
                return;

            root.rawBrightness = val;
            root._currentLoaded = true;
            if (!root.ready)
                return;

            const nextPct = Math.max(0, Math.min(100, Math.round((val / root.maxBrightness) * 100)));
            if (!root._primed) {
                root._lastPercent = nextPct;
                root._primed = true;
            } else if (root._selfWriting) {
                root._lastPercent = nextPct;
                root._selfWriting = false;
                selfWriteFallbackTimer.stop();
            } else if (nextPct !== root._lastPercent) {
                root._lastPercent = nextPct;
                root.osdEvent(nextPct);
            }
        }
        onLoadFailed: {
            root._selfWriting = false;
            selfWriteFallbackTimer.stop();
        }
    }
}

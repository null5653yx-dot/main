pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

import "."

Singleton {
    id: root

    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: sink !== null && sink.ready && sink.audio !== null
    readonly property real maxVolume: Config.volume.allowBoost ? 1.5 : 1.0
    readonly property real volume: (ready && Number.isFinite(sink.audio.volume)) ? sink.audio.volume : 0.0
    readonly property bool muted: ready ? Boolean(sink.audio.muted) : false
    readonly property int percent: Math.round(volume * 100)

    signal osdEvent(int percent, bool muted)

    property bool _primed: false
    property int _lastPercent: -1
    property bool _lastMuted: false

    Timer {
        id: primeTimer
        interval: 450
        repeat: false
        onTriggered: {
            root._lastPercent = root.percent;
            root._lastMuted = root.muted;
            root._primed = true;
        }
    }

    Component.onCompleted: {
        if (ready)
            primeTimer.restart();
    }

    onSinkChanged: {
        _primed = false;
        if (ready)
            primeTimer.restart();
    }

    onReadyChanged: {
        _primed = false;
        if (ready)
            primeTimer.restart();
    }

    onPercentChanged: {
        if (!ready) return;
        if (!_primed) {
            _lastPercent = percent;
            return;
        }
        if (percent !== _lastPercent) {
            _lastPercent = percent;
            osdEvent(percent, muted);
        }
    }

    onMutedChanged: {
        if (!ready) return;
        if (!_primed) {
            _lastMuted = muted;
            return;
        }
        if (muted !== _lastMuted) {
            _lastMuted = muted;
            osdEvent(percent, muted);
        }
    }

    function setVolume(nextVol: real): void {
        if (!ready) return;
        const clamped = Math.max(0.0, Math.min(maxVolume, nextVol));
        sink.audio.volume = clamped;
    }

    function setPercent(pct: int): void {
        setVolume(pct / 100.0);
    }

    function stepPercent(delta: int): void {
        if (!ready) return;
        setVolume((percent + delta) / 100.0);
    }

    function toggleMute(): void {
        if (!ready) return;
        sink.audio.muted = !sink.audio.muted;
    }
}

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

import "."
import "ShellUtils.js" as ShellUtils

Singleton {
    id: root

    readonly property var primaryScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    readonly property var focusedScreen: {
        const mon = Hyprland.focusedMonitor;
        if (mon && mon.name) {
            const screens = Quickshell.screens;
            for (let i = 0; i < screens.length; i++) {
                if (screens[i] && screens[i].name === mon.name)
                    return screens[i];
            }
        }
        return primaryScreen;
    }
    readonly property bool ready: Config.ready
    readonly property bool blurEnabled: Config.appearance.blurEnabled
    readonly property int blurSize: Config.appearance.blurSize
    readonly property int blurPasses: Config.appearance.blurPasses
    readonly property string presetId: Config.theme.presetId
    readonly property bool syncBorders: Config.appearance.syncHyprlandBorders
    readonly property int borderSize: Config.appearance.borderSize

    onReadyChanged: {
        if (ready) {
            syncBlurTimer.restart();
            syncBorderTimer.restart();
        }
    }
    onBlurEnabledChanged: if (ready) syncBlurTimer.restart()
    onBlurSizeChanged: if (ready) syncBlurTimer.restart()
    onBlurPassesChanged: if (ready) syncBlurTimer.restart()
    onPresetIdChanged: if (ready) syncBorderTimer.restart()
    onSyncBordersChanged: if (ready) syncBorderTimer.restart()
    onBorderSizeChanged: if (ready) syncBorderTimer.restart()

    Component.onCompleted: {
        if (ready) {
            syncBlurTimer.restart();
            syncBorderTimer.restart();
        }
    }

    function syncHyprlandBlur(): void {
        if (!Config.ready)
            return;
        const size = Math.max(1, Math.min(20, Config.appearance.blurSize));
        const passes = Math.max(1, Math.min(6, Config.appearance.blurPasses));
        const enabled = Config.appearance.blurEnabled ? "true" : "false";

        const lua = `hl.config({ decoration = { blur = { size = ${size}, passes = ${passes} } } }); `
            + `if _G.quickshellFrameBlurRule then _G.quickshellFrameBlurRule:set_enabled(${enabled}) end; `
            + `if _G.quickshellOsdBlurRule then _G.quickshellOsdBlurRule:set_enabled(${enabled}) end; `
            + `if _G.quickshellLauncherBlurRule then _G.quickshellLauncherBlurRule:set_enabled(${enabled}) end`;
        Quickshell.execDetached(["hyprctl", "eval", lua]);
    }

    function syncHyprlandBorders(): void {
        if (!Config.ready || !Config.appearance.syncHyprlandBorders)
            return;

        const tokens = ThemePresets.byId(Config.theme.presetId).tokens;
        const c1 = ShellUtils.toHyprRgba(tokens.accent, "ee");
        const c2 = ShellUtils.toHyprRgba(tokens.accentAlt, "ee");
        const inactive = ShellUtils.toHyprRgba(tokens.borderSubtle, "99");

        const lua = `hl.config({ general = { border_size = ${Theme.borderWidth}, col = { `
            + `active_border = { colors = {"${c1}", "${c2}"}, angle = 45 }, `
            + `inactive_border = "${inactive}" `
            + `} } })`;
        Quickshell.execDetached(["hyprctl", "eval", lua]);
    }

    function focusWorkspace(target: var): void {
        if (Hyprland.usingLua) {
            if (typeof target === "string") {
                if (target.startsWith("special:")) {
                    const specialName = target.slice("special:".length);
                    Hyprland.dispatch(`hl.dsp.workspace.toggle_special(${JSON.stringify(specialName)})`);
                } else {
                    Hyprland.dispatch(`hl.dsp.focus({ workspace = ${JSON.stringify(target)} })`);
                }
            } else {
                Hyprland.dispatch(`hl.dsp.focus({ workspace = ${Number(target)} })`);
            }
            return;
        }

        if (typeof target === "string") {
            if (target.startsWith("special:"))
                Hyprland.dispatch(`togglespecialworkspace ${target.slice("special:".length)}`);
            else
                Hyprland.dispatch(`workspace ${target}`);
        } else {
            Hyprland.dispatch(`workspace ${Number(target)}`);
        }
    }

    Timer {
        id: syncBlurTimer
        interval: 80
        repeat: false
        onTriggered: root.syncHyprlandBlur()
    }

    Timer {
        id: syncBorderTimer
        interval: 60
        repeat: false
        onTriggered: root.syncHyprlandBorders()
    }
}

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "."
import "ShellUtils.js" as ShellUtils

Singleton {
    id: root

    readonly property string configDir: Quickshell.env("XDG_CONFIG_HOME") || ((Quickshell.env("HOME") || "/home/astal") + "/.config")
    readonly property string configPath: configDir + "/kitty/quickshell-theme.conf"
    readonly property bool ready: Config.ready
    readonly property bool enabled: Config.appearance.syncKittyTheme

    readonly property string _syncDigest: JSON.stringify({
        ready: ready,
        enabled: enabled,
        presetId: Config.theme.presetId,
        windowOpacity: Config.appearance.windowOpacity
    })

    on_SyncDigestChanged: {
        if (ready && enabled)
            syncTimer.restart();
    }

    Component.onCompleted: {
        if (ready && enabled)
            syncTimer.restart();
    }

    function hexToRgb(hex: string): var {
        const clean = ShellUtils.normalizeHex(hex).slice(1);
        return {
            r: parseInt(clean.slice(0, 2), 16) / 255.0,
            g: parseInt(clean.slice(2, 4), 16) / 255.0,
            b: parseInt(clean.slice(4, 6), 16) / 255.0
        };
    }

    function rgbToHsl(r: real, g: real, b: real): var {
        const max = Math.max(r, g, b);
        const min = Math.min(r, g, b);
        const l = (max + min) / 2.0;
        let h = 0.0;
        let s = 0.0;

        if (max !== min) {
            const d = max - min;
            s = l > 0.5 ? d / (2.0 - max - min) : d / (max + min);
            switch (max) {
            case r:
                h = (g - b) / d + (g < b ? 6.0 : 0.0);
                break;
            case g:
                h = (b - r) / d + 2.0;
                break;
            case b:
                h = (r - g) / d + 4.0;
                break;
            }
            h *= 60.0;
        }
        return { h: h, s: s, l: l };
    }

    function hue2rgb(p: real, q: real, t: real): real {
        let tt = t;
        if (tt < 0.0) tt += 1.0;
        if (tt > 1.0) tt -= 1.0;
        if (tt < 1.0 / 6.0) return p + (q - p) * 6.0 * tt;
        if (tt < 0.5) return q;
        if (tt < 2.0 / 3.0) return p + (q - p) * (2.0 / 3.0 - tt) * 6.0;
        return p;
    }

    function hslToHex(h: real, s: real, l: real): string {
        const hh = ((h % 360.0) + 360.0) % 360.0 / 360.0;
        const ss = ShellUtils.clamp(s, 0.0, 1.0);
        const ll = ShellUtils.clamp(l, 0.0, 1.0);
        let r, g, b;

        if (ss === 0.0) {
            r = g = b = ll;
        } else {
            const q = ll < 0.5 ? ll * (1.0 + ss) : ll + ss - ll * ss;
            const p = 2.0 * ll - q;
            r = hue2rgb(p, q, hh + 1.0 / 3.0);
            g = hue2rgb(p, q, hh);
            b = hue2rgb(p, q, hh - 1.0 / 3.0);
        }

        const toByte = v => Math.round(ShellUtils.clamp(v, 0.0, 1.0) * 255.0).toString(16).padStart(2, "0");
        return `#${toByte(r)}${toByte(g)}${toByte(b)}`;
    }

    function hexToHsl(hex: string): var {
        const rgb = hexToRgb(hex);
        return rgbToHsl(rgb.r, rgb.g, rgb.b);
    }

    function shiftColor(hex: string, deltaL: real, deltaS: real): string {
        const hsl = hexToHsl(hex);
        return hslToHex(hsl.h, ShellUtils.clamp(hsl.s + deltaS, 0.0, 1.0), ShellUtils.clamp(hsl.l + deltaL, 0.05, 0.95));
    }

    function pickHueColor(accent: string, accentAlt: string, minHue: real, maxHue: real, fallbackHue: real, targetS: real, targetL: real): string {
        const candidates = [accent, accentAlt];
        for (let i = 0; i < candidates.length; i++) {
            const hsl = hexToHsl(candidates[i]);
            if (hsl.s >= 0.20 && hsl.h >= minHue && hsl.h <= maxHue)
                return ShellUtils.normalizeHex(candidates[i]);
        }
        return hslToHex(fallbackHue, targetS, targetL);
    }

    function buildConfigText(): string {
        const preset = ThemePresets.byId(Config.theme.presetId);
        const tokens = preset.tokens;
        const isDark = preset.polarity === "dark";
        const opacity = ShellUtils.clamp(Config.appearance.windowOpacity, 0.25, 1.0).toFixed(2);
        const norm = h => ShellUtils.normalizeHex(h);

        const red = norm(tokens.danger);
        const green = norm(tokens.success);
        const yellow = norm(tokens.warning);

        // Match saturation & lightness of preset semantic tokens when synthesizing missing ANSI hues
        const redHsl = hexToHsl(red);
        const greenHsl = hexToHsl(green);
        const yellowHsl = hexToHsl(yellow);
        const avgS = ShellUtils.clamp((redHsl.s + greenHsl.s + yellowHsl.s) / 3.0, 0.35, 0.86);
        const avgL = ShellUtils.clamp((redHsl.l + greenHsl.l + yellowHsl.l) / 3.0, isDark ? 0.56 : 0.34, isDark ? 0.74 : 0.48);

        const blue = pickHueColor(tokens.accent, tokens.accentAlt, 200, 255, 215, avgS, avgL);
        const magenta = pickHueColor(tokens.accent, tokens.accentAlt, 255, 335, 288, ShellUtils.clamp(avgS * 0.92, 0.35, 0.84), avgL);
        const cyan = pickHueColor(tokens.accent, tokens.accentAlt, 165, 200, 184, ShellUtils.clamp(avgS * 0.92, 0.35, 0.84), avgL);

        const brightDeltaL = isDark ? 0.08 : -0.06;
        const brightDeltaS = 0.04;

        const color0 = isDark ? norm(tokens.surfaceElevated) : norm(tokens.textPrimary);
        const color8 = norm(tokens.textMuted);
        const color7 = isDark ? norm(tokens.textSecondary) : norm(tokens.borderStrong);
        const color15 = isDark ? norm(tokens.textPrimary) : norm(tokens.surfaceCard);

        return [
            `# Managed by Quickshell (KittyService.qml) - Theme: ${preset.name}`,
            `# Do not edit manually; changes will be overwritten on theme/opacity sync.`,
            "",
            `foreground ${norm(tokens.textPrimary)}`,
            `background ${norm(tokens.windowBase)}`,
            `background_opacity ${opacity}`,
            "",
            `selection_foreground ${norm(tokens.textOnAccent)}`,
            `selection_background ${norm(tokens.accent)}`,
            "",
            `cursor ${norm(tokens.accent)}`,
            `cursor_text_color ${norm(tokens.textOnAccent)}`,
            `url_color ${norm(tokens.accentAlt)}`,
            "",
            `active_border_color ${norm(tokens.accent)}`,
            `inactive_border_color ${norm(tokens.borderSubtle)}`,
            `bell_border_color ${norm(tokens.warning)}`,
            "",
            `tab_bar_background ${norm(tokens.frameBase)}`,
            `tab_bar_margin_color ${norm(tokens.frameBase)}`,
            `active_tab_foreground ${norm(tokens.textOnAccent)}`,
            `active_tab_background ${norm(tokens.accent)}`,
            `inactive_tab_foreground ${norm(tokens.textSecondary)}`,
            `inactive_tab_background ${norm(tokens.surfaceCard)}`,
            "",
            `mark1_foreground ${norm(tokens.textOnAccent)}`,
            `mark1_background ${norm(tokens.accent)}`,
            `mark2_foreground ${norm(tokens.textOnAccent)}`,
            `mark2_background ${norm(tokens.accentAlt)}`,
            `mark3_foreground ${norm(tokens.textOnAccent)}`,
            `mark3_background ${norm(tokens.warning)}`,
            "",
            `# Black`,
            `color0 ${color0}`,
            `color8 ${color8}`,
            `# Red`,
            `color1 ${red}`,
            `color9 ${shiftColor(red, brightDeltaL, brightDeltaS)}`,
            `# Green`,
            `color2 ${green}`,
            `color10 ${shiftColor(green, brightDeltaL, brightDeltaS)}`,
            `# Yellow`,
            `color3 ${yellow}`,
            `color11 ${shiftColor(yellow, brightDeltaL, brightDeltaS)}`,
            `# Blue`,
            `color4 ${blue}`,
            `color12 ${shiftColor(blue, brightDeltaL, brightDeltaS)}`,
            `# Magenta`,
            `color5 ${magenta}`,
            `color13 ${shiftColor(magenta, brightDeltaL, brightDeltaS)}`,
            `# Cyan`,
            `color6 ${cyan}`,
            `color14 ${shiftColor(cyan, brightDeltaL, brightDeltaS)}`,
            `# White`,
            `color7 ${color7}`,
            `color15 ${color15}`,
            ""
        ].join("\n");
    }

    function syncNow(): void {
        if (!ready || !enabled)
            return;
        kittyThemeFile.setText(buildConfigText());
    }

    Timer {
        id: syncTimer
        interval: 90
        repeat: false
        onTriggered: root.syncNow()
    }

    property bool _reloadPending: false

    Process {
        id: reloadProc
        onExited: {
            if (root._reloadPending) {
                root._reloadPending = false;
                exec(["pkill", "-USR1", "-x", "kitty"]);
            }
        }
    }

    FileView {
        id: kittyThemeFile
        path: root.configPath
        atomicWrites: true
        printErrors: false
        onSaved: {
            if (reloadProc.running)
                root._reloadPending = true;
            else
                reloadProc.exec(["pkill", "-USR1", "-x", "kitty"]);
        }
        onSaveFailed: err => {
            console.warn("Kitty theme config save error:", err);
        }
    }
}

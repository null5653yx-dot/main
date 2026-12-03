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
    readonly property string configPath: configDir + "/mako/config"
    readonly property var cfg: Config.mako
    readonly property bool ready: Config.ready

    readonly property string presetId: Config.theme.presetId
    readonly property int frameTop: Config.frame.topThickness
    readonly property int frameSide: Config.frame.sideThickness
    readonly property int frameBottom: Config.frame.bottomThickness

    // Track all relevant properties declaratively so any change schedules a debounced sync
    readonly property string _syncDigest: JSON.stringify({
        ready: ready,
        enabled: cfg.enabled,
        presetId: presetId,
        frameTop: frameTop,
        frameSide: frameSide,
        frameBottom: frameBottom,
        anchor: cfg.anchor,
        defaultTimeout: cfg.defaultTimeout,
        maxVisible: cfg.maxVisible,
        sortOrder: cfg.sortOrder,
        showIcons: cfg.showIcons,
        markup: cfg.markup,
        width: cfg.width,
        height: cfg.height,
        padding: cfg.padding,
        margin: cfg.margin,
        outerMargin: cfg.outerMargin,
        borderSize: Theme.borderWidth,
        borderRadius: cfg.borderRadius,
        fontSize: cfg.fontSize,
        opacity: cfg.opacity
    })

    on_SyncDigestChanged: {
        if (ready && cfg.enabled)
            syncTimer.restart();
    }

    Component.onCompleted: {
        if (ready && cfg.enabled)
            syncTimer.restart();
    }

    function buildConfigText(): string {
        const preset = ThemePresets.byId(Config.theme.presetId);
        const tokens = preset.tokens;

        const topOuter = Config.effectiveFrameTop + cfg.outerMargin;
        const sideOuter = Config.effectiveFrameSide + cfg.outerMargin;
        const bottomOuter = Config.effectiveFrameBottom + cfg.outerMargin;

        const bg = ShellUtils.toMakoColor(tokens.windowBase, cfg.opacity);
        const fg = ShellUtils.toMakoColor(tokens.textPrimary, 1.0);
        const borderNormal = ShellUtils.toMakoColor(tokens.accent, 0.72);
        const borderLow = ShellUtils.toMakoColor(tokens.borderSubtle, 0.85);
        const borderCritical = ShellUtils.toMakoColor(tokens.danger, 1.0);
        const progressBg = ShellUtils.toMakoColor(tokens.accent, 0.24);
        const iconRadius = Math.min(8, cfg.borderRadius);

        return [
            `# Managed by Quickshell (MakoService.qml) - Theme: ${preset.name}`,
            `font=${Theme.fontSans} ${cfg.fontSize}px`,
            `background-color=${bg}`,
            `text-color=${fg}`,
            `border-color=${borderNormal}`,
            `progress-color=over ${progressBg}`,
            "",
            `width=${cfg.width}`,
            `height=${cfg.height}`,
            `outer-margin=${topOuter},${sideOuter},${bottomOuter},${sideOuter}`,
            `margin=${cfg.margin}`,
            `padding=${cfg.padding}`,
            `border-size=${Theme.borderWidth}`,
            `border-radius=${cfg.borderRadius}`,
            `icon-border-radius=${iconRadius}`,
            `max-icon-size=40`,
            "",
            `icons=${cfg.showIcons ? 1 : 0}`,
            `markup=${cfg.markup ? 1 : 0}`,
            `actions=1`,
            `history=1`,
            `max-visible=${cfg.maxVisible}`,
            `sort=${cfg.sortOrder}`,
            `default-timeout=${cfg.defaultTimeout}`,
            `anchor=${cfg.anchor}`,
            `layer=overlay`,
            `format=<b>%s</b>\\n%b`,
            "",
            `[urgency=low]`,
            `border-color=${borderLow}`,
            `default-timeout=${Math.min(cfg.defaultTimeout, 3500)}`,
            "",
            `[urgency=normal]`,
            `border-color=${borderNormal}`,
            "",
            `[urgency=critical]`,
            `border-color=${borderCritical}`,
            `default-timeout=0`,
            ""
        ].join("\n");
    }

    function syncNow(): void {
        if (!ready || !cfg.enabled)
            return;
        makoFile.setText(buildConfigText());
    }

    function sendTestNotification(): void {
        const preset = ThemePresets.byId(Config.theme.presetId);
        Quickshell.execDetached([
            "notify-send",
            "-a", "Quickshell",
            "-i", "preferences-desktop-theme",
            "Mako Theme Synced",
            `Active preset: ${preset.name}`
        ]);
    }

    function dismissAll(): void {
        Quickshell.execDetached(["makoctl", "dismiss", "-a"]);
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
                exec(["makoctl", "reload"]);
            }
        }
    }

    FileView {
        id: makoFile
        path: root.configPath
        atomicWrites: true
        printErrors: false
        onSaved: {
            if (reloadProc.running)
                root._reloadPending = true;
            else
                reloadProc.exec(["makoctl", "reload"]);
        }
        onSaveFailed: err => {
            console.warn("Mako config save error:", err);
        }
    }
}

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "."

Singleton {
    id: root

    readonly property string filePath: Quickshell.shellPath("settings.json")
    readonly property bool ready: initialized
    readonly property int effectiveFrameTop: Math.max(24, adapter.frame.topThickness)
    readonly property int effectiveFrameSide: Math.max(2, adapter.frame.sideThickness)
    readonly property int effectiveFrameBottom: Math.max(2, adapter.frame.bottomThickness)
    property bool initialized: false
    property bool _selfWriting: false
    property bool _reloading: false

    // Expose typed sub-objects from JsonAdapter
    property alias theme: adapter.theme
    property alias appearance: adapter.appearance
    property alias frame: adapter.frame
    property alias workspaces: adapter.workspaces
    property alias clock: adapter.clock
    property alias activeWindow: adapter.activeWindow
    property alias volume: adapter.volume
    property alias brightness: adapter.brightness
    property alias battery: adapter.battery
    property alias systemTray: adapter.systemTray
    property alias osd: adapter.osd
    property alias mako: adapter.mako
    property alias dashboard: adapter.dashboard
    property alias launcher: adapter.launcher

    readonly property var _defaults: ({
        theme: {
            presetId: "obsidian-glass"
        },
        appearance: {
            frameOpacity: 0.86,
            windowOpacity: 0.92,
            blurEnabled: true,
            blurSize: 6,
            blurPasses: 2,
            innerBorderEnabled: true,
            innerBorderOpacity: 0.24,
            borderSize: 5,
            animationsEnabled: true,
            syncHyprlandBorders: true,
            syncKittyTheme: true
        },
        frame: {
            topThickness: 40,
            sideThickness: 10,
            bottomThickness: 10,
            filletRadius: 16
        },
        workspaces: {
            mode: "dynamic",
            fixedCount: 5,
            style: "pills",
            labelType: "numbers",
            showContainer: true,
            showOccupiedDot: true,
            showSpecial: false,
            scrollToSwitch: true,
            itemSize: 24,
            activeScale: 1.6,
            spacing: 6
        },
        clock: {
            use24Hour: true,
            showSeconds: false,
            dateFormat: "short",
            showContainer: true,
            useMonoFont: true,
            fontSize: 13
        },
        activeWindow: {
            displayMode: "title",
            showIcon: true,
            showContainer: true,
            hideWhenEmpty: false,
            maxWidth: 360,
            fontSize: 13,
            useMonoFont: false
        },
        volume: {
            showPercentage: true,
            showContainer: true,
            scrollStep: 5,
            allowBoost: false,
            scrollToAdjust: true,
            clickToMute: true,
            fontSize: 13
        },
        brightness: {
            showPercentage: true,
            showContainer: true,
            scrollStep: 5,
            minBrightness: 5,
            scrollToAdjust: true,
            fontSize: 13
        },
        battery: {
            showPercentage: true,
            showContainer: false,
            lowThreshold: 20,
            fontSize: 13
        },
        systemTray: {
            enabled: true,
            showPassive: false,
            showContainer: false,
            iconSize: 16,
            spacing: 6
        },
        osd: {
            enabled: true,
            showVolume: true,
            showBrightness: true,
            style: "pill",
            position: "bottom",
            animationStyle: "spring",
            timeoutMs: 1600,
            opacity: 0.90,
            scale: 1.0,
            cornerRadius: 16,
            edgeMargin: 28,
            showIcon: true,
            showPercentage: true,
            showLabel: true
        },
        mako: {
            enabled: true,
            anchor: "top-right",
            defaultTimeout: 5000,
            maxVisible: 5,
            sortOrder: "-time",
            showIcons: true,
            markup: true,
            width: 340,
            height: 140,
            padding: 14,
            margin: 8,
            outerMargin: 14,
            borderRadius: 12,
            fontSize: 13,
            opacity: 0.92
        },
        dashboard: {
            showGreeting: true,
            greetingStyle: "time",
            showSeconds: false,
            clockSize: 40,
            clockMono: true,
            showDate: true,
            showUptime: true,
            showBattery: true,
            showPowerProfile: true,
            showThemeChip: true,
            showSettingsButton: true,
            showAudioCard: true,
            showBrightnessCard: true,
            showMediaCard: true,
            showCalendarCard: true,
            showSystemCard: true,
            asciiAnim: "koi",
            asciiOpacity: 0.20,
            hoverEffects: true
        },
        launcher: {
            layout: "spotlight",
            position: "center",
            width: 640,
            maxHeight: 460,
            gridColumns: 5,
            iconSize: 36,
            cornerRadius: 18,
            opacity: 0.94,
            showIcons: true,
            showDescriptions: true,
            showPinnedSection: true,
            prioritizeFrequent: true,
            showActions: true,
            clearQueryOnClose: true,
            animationStyle: "spring"
        }
    })

    function _applyDefaults(target: var, defObj: var): void {
        for (const key in defObj)
            target[key] = defObj[key];
        scheduleSave();
    }

    function scheduleSave(): void {
        if (initialized && !_reloading)
            saveTimer.restart();
    }

    function selectPreset(presetId: string, applySuggestedOpacity: bool): void {
        const preset = ThemePresets.byId(presetId);
        adapter.theme.presetId = preset.id;
        if (applySuggestedOpacity && preset.suggestedFrameOpacity !== undefined)
            adapter.appearance.frameOpacity = preset.suggestedFrameOpacity;
        scheduleSave();
    }

    function resetAppearanceToDefaults(): void {
        const preset = ThemePresets.byId(adapter.theme.presetId);
        _applyDefaults(adapter.appearance, _defaults.appearance);
        if (preset.suggestedFrameOpacity !== undefined)
            adapter.appearance.frameOpacity = preset.suggestedFrameOpacity;
    }

    function resetFrameToDefaults(): void { _applyDefaults(adapter.frame, _defaults.frame); }
    function resetWorkspacesToDefaults(): void { _applyDefaults(adapter.workspaces, _defaults.workspaces); }
    function resetClockToDefaults(): void { _applyDefaults(adapter.clock, _defaults.clock); }
    function resetActiveWindowToDefaults(): void { _applyDefaults(adapter.activeWindow, _defaults.activeWindow); }
    function resetVolumeToDefaults(): void { _applyDefaults(adapter.volume, _defaults.volume); }
    function resetBrightnessToDefaults(): void { _applyDefaults(adapter.brightness, _defaults.brightness); }
    function resetBatteryToDefaults(): void { _applyDefaults(adapter.battery, _defaults.battery); }
    function resetSystemTrayToDefaults(): void { _applyDefaults(adapter.systemTray, _defaults.systemTray); }
    function resetOsdToDefaults(): void { _applyDefaults(adapter.osd, _defaults.osd); }
    function resetMakoToDefaults(): void { _applyDefaults(adapter.mako, _defaults.mako); }
    function resetDashboardToDefaults(): void { _applyDefaults(adapter.dashboard, _defaults.dashboard); }
    function resetLauncherToDefaults(): void { _applyDefaults(adapter.launcher, _defaults.launcher); }

    Timer {
        id: saveTimer
        interval: 220
        repeat: false
        onTriggered: {
            root._selfWriting = true;
            selfWriteResetTimer.stop();
            fileView.writeAdapter();
        }
    }

    Timer {
        id: selfWriteResetTimer
        interval: 250
        repeat: false
        onTriggered: root._selfWriting = false
    }

    FileView {
        id: fileView
        path: root.filePath
        watchChanges: true
        atomicWrites: true
        printErrors: false

        onFileChanged: {
            if (!root._selfWriting) {
                saveTimer.stop();
                root._reloading = true;
                reload();
            }
        }
        onLoaded: Qt.callLater(() => {
            root._reloading = false;
            root.initialized = true;
        })
        onSaved: {
            root.initialized = true;
            selfWriteResetTimer.restart();
        }
        onSaveFailed: err => {
            root._selfWriting = false;
            selfWriteResetTimer.stop();
            console.warn("Config save error:", err);
        }
        onLoadFailed: err => {
            root._reloading = false;
            if (err === FileViewError.FileNotFound) {
                root._selfWriting = true;
                selfWriteResetTimer.stop();
                writeAdapter();
                root.initialized = true;
            } else {
                console.warn("Config load error:", err);
            }
        }

        JsonAdapter {
            id: adapter

            property JsonObject theme: JsonObject {
                property string presetId: root._defaults.theme.presetId
                onPresetIdChanged: root.scheduleSave()
            }

            property JsonObject appearance: JsonObject {
                property real frameOpacity: root._defaults.appearance.frameOpacity
                property real windowOpacity: root._defaults.appearance.windowOpacity
                property bool blurEnabled: root._defaults.appearance.blurEnabled
                property int blurSize: root._defaults.appearance.blurSize
                property int blurPasses: root._defaults.appearance.blurPasses
                property bool innerBorderEnabled: root._defaults.appearance.innerBorderEnabled
                property real innerBorderOpacity: root._defaults.appearance.innerBorderOpacity
                property int borderSize: root._defaults.appearance.borderSize
                property bool animationsEnabled: root._defaults.appearance.animationsEnabled
                property bool syncHyprlandBorders: root._defaults.appearance.syncHyprlandBorders
                property bool syncKittyTheme: root._defaults.appearance.syncKittyTheme

                onFrameOpacityChanged: root.scheduleSave()
                onWindowOpacityChanged: root.scheduleSave()
                onBlurEnabledChanged: root.scheduleSave()
                onBlurSizeChanged: root.scheduleSave()
                onBlurPassesChanged: root.scheduleSave()
                onInnerBorderEnabledChanged: root.scheduleSave()
                onInnerBorderOpacityChanged: root.scheduleSave()
                onBorderSizeChanged: root.scheduleSave()
                onAnimationsEnabledChanged: root.scheduleSave()
                onSyncHyprlandBordersChanged: root.scheduleSave()
                onSyncKittyThemeChanged: root.scheduleSave()
            }

            property JsonObject frame: JsonObject {
                property int topThickness: root._defaults.frame.topThickness
                property int sideThickness: root._defaults.frame.sideThickness
                property int bottomThickness: root._defaults.frame.bottomThickness
                property int filletRadius: root._defaults.frame.filletRadius

                onTopThicknessChanged: root.scheduleSave()
                onSideThicknessChanged: root.scheduleSave()
                onBottomThicknessChanged: root.scheduleSave()
                onFilletRadiusChanged: root.scheduleSave()
            }

            property JsonObject workspaces: JsonObject {
                property string mode: root._defaults.workspaces.mode       // "dynamic" | "fixed"
                property int fixedCount: root._defaults.workspaces.fixedCount
                property string style: root._defaults.workspaces.style        // "pills" | "dots" | "lines" | "blocks" | "underline"
                property string labelType: root._defaults.workspaces.labelType  // "none" | "numbers" | "roman" | "kanji"
                property bool showContainer: root._defaults.workspaces.showContainer
                property bool showOccupiedDot: root._defaults.workspaces.showOccupiedDot
                property bool showSpecial: root._defaults.workspaces.showSpecial
                property bool scrollToSwitch: root._defaults.workspaces.scrollToSwitch
                property int itemSize: root._defaults.workspaces.itemSize
                property real activeScale: root._defaults.workspaces.activeScale
                property int spacing: root._defaults.workspaces.spacing

                onModeChanged: root.scheduleSave()
                onFixedCountChanged: root.scheduleSave()
                onStyleChanged: root.scheduleSave()
                onLabelTypeChanged: root.scheduleSave()
                onShowContainerChanged: root.scheduleSave()
                onShowOccupiedDotChanged: root.scheduleSave()
                onShowSpecialChanged: root.scheduleSave()
                onScrollToSwitchChanged: root.scheduleSave()
                onItemSizeChanged: root.scheduleSave()
                onActiveScaleChanged: root.scheduleSave()
                onSpacingChanged: root.scheduleSave()
            }

            property JsonObject clock: JsonObject {
                property bool use24Hour: root._defaults.clock.use24Hour
                property bool showSeconds: root._defaults.clock.showSeconds
                property string dateFormat: root._defaults.clock.dateFormat // "short" | "full" | "numeric" | "iso"
                property bool showContainer: root._defaults.clock.showContainer
                property bool useMonoFont: root._defaults.clock.useMonoFont
                property int fontSize: root._defaults.clock.fontSize

                onUse24HourChanged: root.scheduleSave()
                onShowSecondsChanged: root.scheduleSave()
                onDateFormatChanged: root.scheduleSave()
                onShowContainerChanged: root.scheduleSave()
                onUseMonoFontChanged: root.scheduleSave()
                onFontSizeChanged: root.scheduleSave()
            }

            property JsonObject activeWindow: JsonObject {
                property string displayMode: root._defaults.activeWindow.displayMode // "title" | "app" | "both"
                property bool showIcon: root._defaults.activeWindow.showIcon
                property bool showContainer: root._defaults.activeWindow.showContainer
                property bool hideWhenEmpty: root._defaults.activeWindow.hideWhenEmpty
                property int maxWidth: root._defaults.activeWindow.maxWidth
                property int fontSize: root._defaults.activeWindow.fontSize
                property bool useMonoFont: root._defaults.activeWindow.useMonoFont

                onDisplayModeChanged: root.scheduleSave()
                onShowIconChanged: root.scheduleSave()
                onShowContainerChanged: root.scheduleSave()
                onHideWhenEmptyChanged: root.scheduleSave()
                onMaxWidthChanged: root.scheduleSave()
                onFontSizeChanged: root.scheduleSave()
                onUseMonoFontChanged: root.scheduleSave()
            }

            property JsonObject volume: JsonObject {
                property bool showPercentage: root._defaults.volume.showPercentage
                property bool showContainer: root._defaults.volume.showContainer
                property int scrollStep: root._defaults.volume.scrollStep
                property bool allowBoost: root._defaults.volume.allowBoost
                property bool scrollToAdjust: root._defaults.volume.scrollToAdjust
                property bool clickToMute: root._defaults.volume.clickToMute
                property int fontSize: root._defaults.volume.fontSize

                onShowPercentageChanged: root.scheduleSave()
                onShowContainerChanged: root.scheduleSave()
                onScrollStepChanged: root.scheduleSave()
                onAllowBoostChanged: root.scheduleSave()
                onScrollToAdjustChanged: root.scheduleSave()
                onClickToMuteChanged: root.scheduleSave()
                onFontSizeChanged: root.scheduleSave()
            }

            property JsonObject brightness: JsonObject {
                property bool showPercentage: root._defaults.brightness.showPercentage
                property bool showContainer: root._defaults.brightness.showContainer
                property int scrollStep: root._defaults.brightness.scrollStep
                property int minBrightness: root._defaults.brightness.minBrightness
                property bool scrollToAdjust: root._defaults.brightness.scrollToAdjust
                property int fontSize: root._defaults.brightness.fontSize

                onShowPercentageChanged: root.scheduleSave()
                onShowContainerChanged: root.scheduleSave()
                onScrollStepChanged: root.scheduleSave()
                onMinBrightnessChanged: root.scheduleSave()
                onScrollToAdjustChanged: root.scheduleSave()
                onFontSizeChanged: root.scheduleSave()
            }

            property JsonObject battery: JsonObject {
                property bool showPercentage: root._defaults.battery.showPercentage
                property bool showContainer: root._defaults.battery.showContainer
                property int lowThreshold: root._defaults.battery.lowThreshold
                property int fontSize: root._defaults.battery.fontSize

                onShowPercentageChanged: root.scheduleSave()
                onShowContainerChanged: root.scheduleSave()
                onLowThresholdChanged: root.scheduleSave()
                onFontSizeChanged: root.scheduleSave()
            }

            property JsonObject systemTray: JsonObject {
                property bool enabled: root._defaults.systemTray.enabled
                property bool showPassive: root._defaults.systemTray.showPassive
                property bool showContainer: root._defaults.systemTray.showContainer
                property int iconSize: root._defaults.systemTray.iconSize
                property int spacing: root._defaults.systemTray.spacing

                onEnabledChanged: root.scheduleSave()
                onShowPassiveChanged: root.scheduleSave()
                onShowContainerChanged: root.scheduleSave()
                onIconSizeChanged: root.scheduleSave()
                onSpacingChanged: root.scheduleSave()
            }

            property JsonObject osd: JsonObject {
                property bool enabled: root._defaults.osd.enabled
                property bool showVolume: root._defaults.osd.showVolume
                property bool showBrightness: root._defaults.osd.showBrightness
                property string style: root._defaults.osd.style           // "pill" | "card" | "vertical" | "minimal" | "ring"
                property string position: root._defaults.osd.position      // "bottom" | "top" | "left" | "right" | "top-right" | "bottom-right"
                property string animationStyle: root._defaults.osd.animationStyle // "spring" | "smooth"
                property int timeoutMs: root._defaults.osd.timeoutMs
                property real opacity: root._defaults.osd.opacity
                property real scale: root._defaults.osd.scale
                property int cornerRadius: root._defaults.osd.cornerRadius
                property int edgeMargin: root._defaults.osd.edgeMargin
                property bool showIcon: root._defaults.osd.showIcon
                property bool showPercentage: root._defaults.osd.showPercentage
                property bool showLabel: root._defaults.osd.showLabel

                onEnabledChanged: root.scheduleSave()
                onShowVolumeChanged: root.scheduleSave()
                onShowBrightnessChanged: root.scheduleSave()
                onStyleChanged: root.scheduleSave()
                onPositionChanged: root.scheduleSave()
                onAnimationStyleChanged: root.scheduleSave()
                onTimeoutMsChanged: root.scheduleSave()
                onOpacityChanged: root.scheduleSave()
                onScaleChanged: root.scheduleSave()
                onCornerRadiusChanged: root.scheduleSave()
                onEdgeMarginChanged: root.scheduleSave()
                onShowIconChanged: root.scheduleSave()
                onShowPercentageChanged: root.scheduleSave()
                onShowLabelChanged: root.scheduleSave()
            }

            property JsonObject mako: JsonObject {
                property bool enabled: root._defaults.mako.enabled
                property string anchor: root._defaults.mako.anchor
                property int defaultTimeout: root._defaults.mako.defaultTimeout
                property int maxVisible: root._defaults.mako.maxVisible
                property string sortOrder: root._defaults.mako.sortOrder
                property bool showIcons: root._defaults.mako.showIcons
                property bool markup: root._defaults.mako.markup
                property int width: root._defaults.mako.width
                property int height: root._defaults.mako.height
                property int padding: root._defaults.mako.padding
                property int margin: root._defaults.mako.margin
                property int outerMargin: root._defaults.mako.outerMargin
                property int borderRadius: root._defaults.mako.borderRadius
                property int fontSize: root._defaults.mako.fontSize
                property real opacity: root._defaults.mako.opacity

                onEnabledChanged: root.scheduleSave()
                onAnchorChanged: root.scheduleSave()
                onDefaultTimeoutChanged: root.scheduleSave()
                onMaxVisibleChanged: root.scheduleSave()
                onSortOrderChanged: root.scheduleSave()
                onShowIconsChanged: root.scheduleSave()
                onMarkupChanged: root.scheduleSave()
                onWidthChanged: root.scheduleSave()
                onHeightChanged: root.scheduleSave()
                onPaddingChanged: root.scheduleSave()
                onMarginChanged: root.scheduleSave()
                onOuterMarginChanged: root.scheduleSave()
                onBorderRadiusChanged: root.scheduleSave()
                onFontSizeChanged: root.scheduleSave()
                onOpacityChanged: root.scheduleSave()
            }

            property JsonObject dashboard: JsonObject {
                property bool showGreeting: root._defaults.dashboard.showGreeting
                property string greetingStyle: root._defaults.dashboard.greetingStyle // "time" | "host" | "minimal"
                property bool showSeconds: root._defaults.dashboard.showSeconds
                property int clockSize: root._defaults.dashboard.clockSize
                property bool clockMono: root._defaults.dashboard.clockMono
                property bool showDate: root._defaults.dashboard.showDate
                property bool showUptime: root._defaults.dashboard.showUptime
                property bool showBattery: root._defaults.dashboard.showBattery
                property bool showPowerProfile: root._defaults.dashboard.showPowerProfile
                property bool showThemeChip: root._defaults.dashboard.showThemeChip
                property bool showSettingsButton: root._defaults.dashboard.showSettingsButton
                property bool showAudioCard: root._defaults.dashboard.showAudioCard
                property bool showBrightnessCard: root._defaults.dashboard.showBrightnessCard
                property bool showMediaCard: root._defaults.dashboard.showMediaCard
                property bool showCalendarCard: root._defaults.dashboard.showCalendarCard
                property bool showSystemCard: root._defaults.dashboard.showSystemCard
                property string asciiAnim: root._defaults.dashboard.asciiAnim // "none" | "koi" | "stars" | "rain" | "waves" | "sakura"
                property real asciiOpacity: root._defaults.dashboard.asciiOpacity
                property bool hoverEffects: root._defaults.dashboard.hoverEffects

                onShowGreetingChanged: root.scheduleSave()
                onGreetingStyleChanged: root.scheduleSave()
                onShowSecondsChanged: root.scheduleSave()
                onClockSizeChanged: root.scheduleSave()
                onClockMonoChanged: root.scheduleSave()
                onShowDateChanged: root.scheduleSave()
                onShowUptimeChanged: root.scheduleSave()
                onShowBatteryChanged: root.scheduleSave()
                onShowPowerProfileChanged: root.scheduleSave()
                onShowThemeChipChanged: root.scheduleSave()
                onShowSettingsButtonChanged: root.scheduleSave()
                onShowAudioCardChanged: root.scheduleSave()
                onShowBrightnessCardChanged: root.scheduleSave()
                onShowMediaCardChanged: root.scheduleSave()
                onShowCalendarCardChanged: root.scheduleSave()
                onShowSystemCardChanged: root.scheduleSave()
                onAsciiAnimChanged: root.scheduleSave()
                onAsciiOpacityChanged: root.scheduleSave()
                onHoverEffectsChanged: root.scheduleSave()
            }

            property JsonObject launcher: JsonObject {
                property string layout: root._defaults.launcher.layout      // "spotlight" | "list" | "grid" | "split" | "launchpad" | "drawer"
                property string position: root._defaults.launcher.position       // "center" | "top" | "bottom"
                property int width: root._defaults.launcher.width
                property int maxHeight: root._defaults.launcher.maxHeight
                property int gridColumns: root._defaults.launcher.gridColumns
                property int iconSize: root._defaults.launcher.iconSize
                property int cornerRadius: root._defaults.launcher.cornerRadius
                property real opacity: root._defaults.launcher.opacity
                property bool showIcons: root._defaults.launcher.showIcons
                property bool showDescriptions: root._defaults.launcher.showDescriptions
                property bool showPinnedSection: root._defaults.launcher.showPinnedSection
                property bool prioritizeFrequent: root._defaults.launcher.prioritizeFrequent
                property bool showActions: root._defaults.launcher.showActions
                property bool clearQueryOnClose: root._defaults.launcher.clearQueryOnClose
                property string animationStyle: root._defaults.launcher.animationStyle // "spring" | "smooth"

                onLayoutChanged: root.scheduleSave()
                onPositionChanged: root.scheduleSave()
                onWidthChanged: root.scheduleSave()
                onMaxHeightChanged: root.scheduleSave()
                onGridColumnsChanged: root.scheduleSave()
                onIconSizeChanged: root.scheduleSave()
                onCornerRadiusChanged: root.scheduleSave()
                onOpacityChanged: root.scheduleSave()
                onShowIconsChanged: root.scheduleSave()
                onShowDescriptionsChanged: root.scheduleSave()
                onShowPinnedSectionChanged: root.scheduleSave()
                onPrioritizeFrequentChanged: root.scheduleSave()
                onShowActionsChanged: root.scheduleSave()
                onClearQueryOnCloseChanged: root.scheduleSave()
                onAnimationStyleChanged: root.scheduleSave()
            }
        }
    }
}

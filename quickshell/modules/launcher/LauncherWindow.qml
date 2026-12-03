pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import "../../core"
import "../../components"
import "views"

Scope {
    id: root

    readonly property var cfg: Config.launcher
    readonly property string layoutMode: cfg.layout
    readonly property bool isOpen: ShellState.launcherOpen
    readonly property bool isGrid: layoutMode === "grid" || layoutMode === "launchpad" || layoutMode === "drawer"
    readonly property bool isSpotlightCompact: layoutMode === "spotlight" && queryText.trim().length === 0
    readonly property bool isLaunchpad: layoutMode === "launchpad"
    readonly property bool isDrawer: layoutMode === "drawer"

    property string queryText: ""
    property int selectedIndex: 0
    property var contextItem: null
    property bool contextOpen: false
    property real contextX: 0
    property real contextY: 0

    readonly property var results: (root.isOpen || launcherSurface.opacity > 0.01)
        ? LauncherService.queryApps(queryText)
        : []
    readonly property int visibleCount: isSpotlightCompact ? launcherSurface.pinnedStripItems.length : results.length
    readonly property var currentItem: {
        if (selectedIndex < 0)
            return null;
        if (isSpotlightCompact)
            return selectedIndex < launcherSurface.pinnedStripItems.length ? launcherSurface.pinnedStripItems[selectedIndex] : null;
        return selectedIndex < results.length ? results[selectedIndex] : null;
    }

    onVisibleCountChanged: {
        if (visibleCount === 0)
            selectedIndex = -1;
        else if (selectedIndex < 0 || selectedIndex >= visibleCount)
            selectedIndex = 0;
    }

    function openContextMenu(itemData: var, sceneX: real, sceneY: real): void {
        contextItem = itemData;
        const menuW = Math.max(actionMenu.implicitWidth, 230 + Theme.borderWidth * 2) + 12;
        const menuH = Math.max(actionMenu.implicitHeight, actionMenu.estimatedHeight) + 12;
        contextX = Math.max(12, Math.min(launcherWin.width - menuW, sceneX));
        contextY = Math.max(12, Math.min(launcherWin.height - menuH, sceneY));
        contextOpen = true;
    }

    function closeContextMenu(): void {
        contextOpen = false;
        contextItem = null;
    }

    function moveSelection(delta: int): void {
        if (visibleCount === 0)
            return;
        const next = Math.max(0, Math.min(visibleCount - 1, selectedIndex + delta));
        selectedIndex = next;
    }

    function launchSelected(): void {
        if (currentItem && currentItem.app)
            LauncherService.launchApp(currentItem.app);
    }

    function resetSearch(): void {
        queryText = "";
        searchInput.text = "";
        selectedIndex = visibleCount > 0 ? 0 : -1;
    }

    Connections {
        target: ShellState
        function onLauncherOpenChanged(): void {
            root.closeContextMenu();
            if (ShellState.launcherOpen) {
                root.selectedIndex = root.visibleCount > 0 ? 0 : -1;
                Qt.callLater(() => {
                    searchInput.forceActiveFocus();
                    searchInput.selectAll();
                });
            } else if (root.cfg.clearQueryOnClose) {
                root.resetSearch();
            }
        }
    }

    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged(): void {
            if (root.isOpen)
                ShellState.closeLauncher();
        }
    }

    PanelWindow {
        id: launcherWin

        screen: HyprlandBridge.focusedScreen
        visible: root.isOpen || launcherSurface.opacity > 0.01
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-launcher"
        WlrLayershell.keyboardFocus: root.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Shortcut {
            sequence: "Escape"
            enabled: root.isOpen
            onActivated: {
                if (root.contextOpen)
                    root.closeContextMenu();
                else
                    ShellState.closeLauncher();
            }
        }

        Region { id: emptyRegion }
        Region {
            id: fullRegion
            x: 0
            y: 0
            width: launcherWin.width
            height: launcherWin.height
        }
        Region {
            id: surfaceBlurRegion
            x: launcherSurface.x
            y: launcherSurface.y
            width: launcherSurface.width
            height: launcherSurface.height
            radius: Math.round(launcherSurface.radius)
        }

        mask: root.isOpen ? fullRegion : emptyRegion
        BackgroundEffect.blurRegion: Config.appearance.blurEnabled && (root.isOpen || launcherSurface.opacity > 0.25) ? surfaceBlurRegion : emptyRegion

        // Backdrop scrim / click-outside-to-dismiss
        Rectangle {
            anchors.fill: parent
            color: root.isLaunchpad
                ? Theme.withAlpha(Theme.frameBase, root.isOpen ? 0.55 : 0.0)
                : Theme.withAlpha("#000000", root.isOpen ? 0.22 : 0.0)

            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (root.contextOpen)
                        root.closeContextMenu();
                    else
                        ShellState.closeLauncher();
                }
            }
        }

        // Main Launcher Surface
        Rectangle {
            id: launcherSurface

            readonly property int frameTop: Config.effectiveFrameTop
            readonly property int frameSide: Config.effectiveFrameSide
            readonly property int frameBottom: Config.effectiveFrameBottom
            readonly property int usableW: Math.max(320, launcherWin.width - frameSide * 2 - 24)
            readonly property int usableH: Math.max(240, launcherWin.height - frameTop - frameBottom - 24)

            readonly property int targetWidth: {
                if (root.isLaunchpad)
                    return Math.max(480, launcherWin.width - frameSide * 2 - 48);
                if (root.isDrawer)
                    return Math.min(usableW, Math.max(root.cfg.width, 860));
                if (root.layoutMode === "split")
                    return Math.min(usableW, Math.max(root.cfg.width, 780));
                return Math.min(usableW, root.cfg.width);
            }

            readonly property int compactSpotlightHeight: {
                const pad = (root.isLaunchpad ? Theme.spaceXl : Theme.spaceMd) + (root.isLaunchpad ? 0 : Theme.borderWidth);
                const stripH = (root.cfg.showPinnedSection && pinnedStripItems.length > 0)
                    ? (spotlightStrip.implicitHeight + Theme.spaceMd)
                    : 0;
                return searchBox.implicitHeight + stripH + pad * 2;
            }

            readonly property int targetHeight: {
                if (root.isLaunchpad)
                    return Math.max(360, launcherWin.height - frameTop - frameBottom - 48);
                if (root.isDrawer)
                    return Math.min(usableH, Math.max(320, Math.min(root.cfg.maxHeight, 440)));
                if (root.isSpotlightCompact)
                    return compactSpotlightHeight;
                return Math.min(usableH, root.cfg.maxHeight);
            }

            readonly property var pinnedStripItems: {
                if (!root.cfg.showPinnedSection)
                    return [];
                return root.results.filter(r => r.pinned || r.launchCount > 0).slice(0, 6);
            }

            width: targetWidth
            height: targetHeight
            x: Math.round((launcherWin.width - width) / 2)
            y: {
                if (root.isDrawer)
                    return launcherWin.height - frameBottom - height;
                if (root.isLaunchpad)
                    return Math.round(frameTop + (launcherWin.height - frameTop - frameBottom - height) / 2);
                if (root.cfg.position === "top")
                    return frameTop + 32;
                if (root.cfg.position === "bottom")
                    return launcherWin.height - frameBottom - height - 24;
                return Math.round(frameTop + (launcherWin.height - frameTop - frameBottom - height) / 2);
            }

            radius: root.cfg.cornerRadius
            color: Theme.withAlpha(Theme.windowBase, root.cfg.opacity)
            border.width: root.isLaunchpad ? 0 : Theme.borderWidth
            border.color: Theme.withAlpha(Theme.accent, 0.72)
            clip: true

            opacity: root.isOpen ? 1.0 : 0.0
            scale: root.isDrawer ? 1.0 : (root.isOpen ? 1.0 : (root.cfg.animationStyle === "spring" ? 0.93 : 0.97))

            transform: Translate {
                y: root.isDrawer
                    ? (root.isOpen ? 0 : 40)
                    : (root.isOpen ? 0 : (root.cfg.position === "top" ? -14 : 10))
                Behavior on y {
                    NumberAnimation {
                        duration: Theme.animationsOn ? (root.cfg.animationStyle === "spring" ? 240 : 160) : 0
                        easing.type: root.cfg.animationStyle === "spring" ? Easing.OutBack : Easing.OutCubic
                        easing.overshoot: 1.1
                    }
                }
            }

            Behavior on height {
                NumberAnimation {
                    duration: Theme.animationsOn ? 170 : 0
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on opacity { NumberAnimation { duration: Theme.animationsOn ? 140 : 0; easing.type: Easing.OutQuad } }
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.animationsOn ? (root.cfg.animationStyle === "spring" ? 230 : 150) : 0
                    easing.type: root.cfg.animationStyle === "spring" ? Easing.OutBack : Easing.OutCubic
                    easing.overshoot: 1.15
                }
            }

            // Swallow clicks inside the launcher surface so backdrop MouseArea doesn't fire
            MouseArea {
                anchors.fill: parent
                onClicked: root.closeContextMenu()
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: (root.isLaunchpad ? Theme.spaceXl : Theme.spaceMd) + (root.isLaunchpad ? 0 : Theme.borderWidth)
                spacing: Theme.spaceSm

                // ── SEARCH BAR ───────────────────────────────────────────────
                Rectangle {
                    id: searchBox
                    Layout.fillWidth: true
                    Layout.maximumWidth: root.isLaunchpad ? 620 : parent.width
                    Layout.alignment: Qt.AlignHCenter
                    implicitHeight: Math.max(46, 36 + Theme.borderWidth * 2)
                    radius: height / 2
                    color: searchInput.activeFocus
                        ? Theme.surfaceElevated
                        : (searchHover.hovered ? Theme.withAlpha(Theme.surfaceElevated, 0.92) : Theme.surfaceInput)
                    border.width: Theme.borderWidth
                    border.color: searchInput.activeFocus
                        ? Theme.withAlpha(Theme.accent, 0.8)
                        : (searchHover.hovered ? Theme.withAlpha(Theme.borderStrong, 0.85) : Theme.withAlpha(Theme.borderSubtle, 0.7))

                    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

                    HoverHandler { id: searchHover }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14 + Theme.borderWidth
                        anchors.rightMargin: 10 + Theme.borderWidth
                        spacing: 10

                        StyledText {
                            text: "\uf002"
                            mono: true
                            font.pixelSize: 14
                            color: searchInput.activeFocus ? Theme.accent : Theme.textMuted
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                visible: searchInput.text.length === 0
                                text: "Search applications..."
                                font.pixelSize: 14
                                color: Theme.textMuted
                            }

                            TextInput {
                                id: searchInput
                                anchors.fill: parent
                                verticalAlignment: TextInput.AlignVCenter
                                font.family: Theme.fontSans
                                font.pixelSize: 14
                                color: Theme.textPrimary
                                selectionColor: Theme.accent
                                selectedTextColor: Theme.textOnAccent
                                clip: true

                                onTextChanged: {
                                    root.queryText = text;
                                    root.selectedIndex = root.results.length > 0 ? 0 : -1;
                                    root.closeContextMenu();
                                }

                                Keys.onPressed: event => {
                                    if (event.key === Qt.Key_Escape) {
                                        if (root.contextOpen)
                                            root.closeContextMenu();
                                        else
                                            ShellState.closeLauncher();
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        if (root.contextOpen) {
                                            actionMenu.activateSelected();
                                        } else if (root.cfg.showActions && (event.modifiers & Qt.ControlModifier) && root.currentItem && root.currentItem.app.actions.length > 0) {
                                            LauncherService.launchAction(root.currentItem.app, root.currentItem.app.actions[0]);
                                        } else {
                                            root.launchSelected();
                                        }
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Down) {
                                        if (root.contextOpen)
                                            actionMenu.moveSelection(1);
                                        else
                                            root.moveSelection(root.isGrid ? gridView.actualColumns : (root.isSpotlightCompact ? 3 : 1));
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Up) {
                                        if (root.contextOpen)
                                            actionMenu.moveSelection(-1);
                                        else
                                            root.moveSelection(root.isGrid ? -gridView.actualColumns : (root.isSpotlightCompact ? -3 : -1));
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Left && (((root.isGrid || root.isSpotlightCompact) && text.length === 0) || (event.modifiers & Qt.ControlModifier))) {
                                        if (!root.contextOpen)
                                            root.moveSelection(-1);
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Right && (((root.isGrid || root.isSpotlightCompact) && text.length === 0) || (event.modifiers & Qt.ControlModifier))) {
                                        if (!root.contextOpen)
                                            root.moveSelection(1);
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Tab) {
                                        if (root.contextOpen)
                                            actionMenu.moveSelection(1);
                                        else
                                            root.moveSelection(1);
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Backtab) {
                                        if (root.contextOpen)
                                            actionMenu.moveSelection(-1);
                                        else
                                            root.moveSelection(-1);
                                        event.accepted = true;
                                    } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_P) {
                                        if (root.currentItem)
                                            LauncherService.togglePin(root.currentItem.app.id);
                                        event.accepted = true;
                                    } else if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_Period || event.key === Qt.Key_K)) {
                                        if (root.contextOpen)
                                            root.closeContextMenu();
                                        else if (root.currentItem)
                                            root.openContextMenu(root.currentItem, launcherSurface.x + launcherSurface.width / 2, launcherSurface.y + 80);
                                        event.accepted = true;
                                    }
                                }
                            }
                        }

                        // Result count badge
                        Rectangle {
                            visible: root.queryText.length > 0 || !root.isSpotlightCompact
                            implicitWidth: countTxt.implicitWidth + 12
                            implicitHeight: 22
                            radius: Theme.radiusXs
                            color: Theme.surfaceElevated

                            StyledText {
                                id: countTxt
                                anchors.centerIn: parent
                                text: `${root.results.length}`
                                mono: true
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }

                        // Clear query button
                        Rectangle {
                            visible: searchInput.text.length > 0
                            implicitWidth: 26
                            implicitHeight: 26
                            radius: Theme.radiusXs
                            color: Theme.withAlpha(Theme.surfaceCardHover, clearMouse.containsMouse ? 1.0 : 0.0)
                            scale: clearMouse.pressed ? 0.90 : (clearMouse.containsMouse ? 1.06 : 1.0)

                            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                            Behavior on scale { NumberAnimation { duration: clearMouse.pressed ? Theme.animFast : Theme.animNormal; easing.type: clearMouse.pressed ? Easing.OutQuad : Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }

                            StyledText {
                                anchors.centerIn: parent
                                text: "\uf00d"
                                mono: true
                                font.pixelSize: 12
                                color: clearMouse.containsMouse ? Theme.textPrimary : Theme.textMuted
                            }

                            MouseArea {
                                id: clearMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.resetSearch();
                                    searchInput.forceActiveFocus();
                                }
                            }
                        }

                        // Settings shortcut
                        Rectangle {
                            implicitWidth: 26
                            implicitHeight: 26
                            radius: Theme.radiusXs
                            color: Theme.withAlpha(Theme.surfaceCardHover, gearMouse.containsMouse ? 1.0 : 0.0)
                            scale: gearMouse.pressed ? 0.90 : (gearMouse.containsMouse ? 1.06 : 1.0)

                            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                            Behavior on scale { NumberAnimation { duration: gearMouse.pressed ? Theme.animFast : Theme.animNormal; easing.type: gearMouse.pressed ? Easing.OutQuad : Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }

                            StyledText {
                                anchors.centerIn: parent
                                text: "\uf013"
                                mono: true
                                font.pixelSize: 12
                                color: gearMouse.containsMouse ? Theme.accent : Theme.textMuted
                            }

                            MouseArea {
                                id: gearMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    ShellState.closeLauncher();
                                    ShellState.openSettings("launcher");
                                }
                            }
                        }
                    }
                }

                // ── SPOTLIGHT COMPACT QUICK LAUNCH (WHEN EMPTY) ──────────────
                ColumnLayout {
                    id: spotlightStrip
                    visible: root.isSpotlightCompact && launcherSurface.pinnedStripItems.length > 0
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.spaceXs
                    spacing: Theme.spaceXs
                    implicitHeight: quickLaunchLabel.implicitHeight + Theme.spaceXs + spotlightGrid.implicitHeight

                    property bool _ready: false
                    onVisibleChanged: {
                        if (visible) {
                            _ready = false;
                            Qt.callLater(() => spotlightStrip._ready = true);
                        } else {
                            _ready = false;
                        }
                    }

                    StyledText {
                        id: quickLaunchLabel
                        text: "Quick Launch"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.textMuted
                        Layout.leftMargin: 4
                    }

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: spotlightGrid.implicitHeight

                        // Gliding active selection pill
                        Rectangle {
                            id: spotlightActivePill
                            readonly property Item targetChip: (root.selectedIndex >= 0 && root.selectedIndex < chipRepeater.count)
                                ? chipRepeater.itemAt(root.selectedIndex) : null

                            visible: targetChip !== null
                            x: targetChip ? targetChip.x : 0
                            y: targetChip ? targetChip.y : 0
                            width: targetChip ? targetChip.width : 0
                            height: targetChip ? targetChip.height : 42
                            radius: Theme.radiusMd
                            color: Theme.accentSoft

                            Behavior on x {
                                enabled: spotlightStrip._ready && Theme.animationsOn
                                NumberAnimation {
                                    duration: Theme.animGlide
                                    easing.type: Easing.OutBack
                                    easing.overshoot: Theme.animGlideOvershoot
                                }
                            }
                            Behavior on y {
                                enabled: spotlightStrip._ready && Theme.animationsOn
                                NumberAnimation {
                                    duration: Theme.animGlide
                                    easing.type: Easing.OutBack
                                    easing.overshoot: Theme.animGlideOvershoot
                                }
                            }
                            Behavior on width {
                                enabled: spotlightStrip._ready && Theme.animationsOn
                                NumberAnimation {
                                    duration: Theme.animGlide
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        GridLayout {
                            id: spotlightGrid
                            anchors.left: parent.left
                            anchors.right: parent.right
                            columns: 3
                            columnSpacing: 8
                            rowSpacing: 8

                            Repeater {
                                id: chipRepeater
                                model: (root.isSpotlightCompact && launcherSurface.pinnedStripItems.length > 0)
                                    ? launcherSurface.pinnedStripItems : []

                                delegate: Rectangle {
                                    id: chip
                                    required property var modelData
                                    required property int index
                                    readonly property var app: modelData.app
                                    readonly property bool isSel: index === root.selectedIndex

                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    implicitHeight: 42
                                    radius: Theme.radiusMd
                                    color: "transparent"
                                    border.width: 0
                                    scale: chipMouse.pressed ? 0.96 : (chipMouse.containsMouse && !isSel ? 1.02 : 1.0)

                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: chipMouse.pressed ? Theme.animFast : Theme.animNormal
                                            easing.type: chipMouse.pressed ? Easing.OutQuad : Easing.OutBack
                                            easing.overshoot: Theme.animSpringOvershoot
                                        }
                                    }

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: parent.radius
                                        color: Theme.withAlpha(Theme.textPrimary, 0.04)
                                        opacity: chip.isSel ? 0.0 : 1.0
                                        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                                    }

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: parent.radius
                                        color: Theme.surfaceCardHover
                                        opacity: (!chip.isSel && chipMouse.containsMouse) ? 1.0 : 0.0
                                        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        IconImage {
                                            visible: Config.launcher.showIcons && chip.app.iconSource.length > 0
                                            source: chip.app.iconSource
                                            implicitSize: 22
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        StyledText {
                                            text: chip.app.name
                                            font.pixelSize: 13
                                            font.weight: chip.isSel ? Font.DemiBold : Font.Medium
                                            color: chip.isSel ? Theme.textPrimary : (chipMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary)
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true

                                            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                                        }

                                        Rectangle {
                                            visible: chip.modelData.pinned
                                            implicitWidth: 5
                                            implicitHeight: 5
                                            radius: 2.5
                                            color: Theme.accent
                                            opacity: chip.isSel ? 1.0 : 0.65
                                        }
                                    }

                                    MouseArea {
                                        id: chipMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: mouse => {
                                            root.selectedIndex = chip.index;
                                            if (mouse.button === Qt.RightButton) {
                                                const pt = chip.mapToItem(null, mouse.x, mouse.y);
                                                root.openContextMenu(chip.modelData, pt.x, pt.y);
                                            } else {
                                                LauncherService.launchApp(chip.app);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ── RESULTS BODY (PER LAYOUT) ────────────────────────────────
                Item {
                    visible: !root.isSpotlightCompact
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // Empty search state
                    ColumnLayout {
                        visible: root.results.length === 0
                        anchors.centerIn: parent
                        spacing: 6

                        StyledText {
                            text: "\uf002"
                            mono: true
                            font.pixelSize: 24
                            color: Theme.textMuted
                            Layout.alignment: Qt.AlignHCenter
                        }

                        StyledText {
                            text: `No applications matching "${root.queryText}"`
                            font.pixelSize: 13
                            color: Theme.textSecondary
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }

                    // 1. List / Spotlight expanded view
                    LauncherListView {
                        visible: (root.layoutMode === "list" || root.layoutMode === "spotlight") && root.results.length > 0
                        anchors.fill: parent
                        items: visible ? root.results : []
                        currentIndex: root.selectedIndex
                        compactMode: root.layoutMode === "spotlight"
                        onItemSelected: idx => root.selectedIndex = idx
                        onItemActivated: itemData => LauncherService.launchApp(itemData.app)
                        onContextMenuRequested: (itemData, sx, sy) => root.openContextMenu(itemData, sx, sy)
                    }

                    // 2. Grid / Launchpad / Drawer view
                    LauncherGridView {
                        id: gridView
                        visible: root.isGrid && root.results.length > 0
                        anchors.fill: parent
                        items: visible ? root.results : []
                        currentIndex: root.selectedIndex
                        columns: root.isLaunchpad ? Math.max(root.cfg.gridColumns + 1, 6) : root.cfg.gridColumns
                        spacious: root.isLaunchpad
                        onItemSelected: idx => root.selectedIndex = idx
                        onItemActivated: itemData => LauncherService.launchApp(itemData.app)
                        onContextMenuRequested: (itemData, sx, sy) => root.openContextMenu(itemData, sx, sy)
                    }

                    // 3. Split Preview view
                    RowLayout {
                        visible: root.layoutMode === "split" && root.results.length > 0
                        anchors.fill: parent
                        spacing: Theme.spaceMd

                        LauncherListView {
                            Layout.fillHeight: true
                            Layout.preferredWidth: Math.round(parent.width * 0.52)
                            items: (root.layoutMode === "split" && root.results.length > 0) ? root.results : []
                            currentIndex: root.selectedIndex
                            compactMode: true
                            showInlineActions: false
                            onItemSelected: idx => root.selectedIndex = idx
                            onItemActivated: itemData => LauncherService.launchApp(itemData.app)
                            onContextMenuRequested: (itemData, sx, sy) => root.openContextMenu(itemData, sx, sy)
                        }

                        LauncherSplitPane {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            itemData: root.layoutMode === "split" ? root.currentItem : null
                        }
                    }
                }

                // ── FOOTER KEYBIND HINTS ─────────────────────────────────────
                RowLayout {
                    visible: !root.isSpotlightCompact
                    Layout.fillWidth: true
                    spacing: Theme.spaceMd

                    StyledText {
                        text: "↵ Launch   Ctrl+P Pin   RMB Actions   Esc Close"
                        font.pixelSize: 11
                        color: Theme.textMuted
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }

                    StyledText {
                        text: root.layoutMode.toUpperCase()
                        mono: true
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        color: Theme.accent
                    }
                }
            }
        }

        // Context / Sub-actions popover
        LauncherActionMenu {
            id: actionMenu
            x: root.contextX
            y: root.contextY
            open: root.contextOpen
            itemData: root.contextItem
            onCloseRequested: {
                root.closeContextMenu();
                searchInput.forceActiveFocus();
            }
        }
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import "../../../core"
import "../../../components"

ShellCard {
    id: root

    readonly property var cfg: Config.dashboard
    readonly property bool fx: cfg.hoverEffects

    property int selectedIndex: -1
    property real livePosition: 0
    property real _pendingSeekPos: -1

    readonly property var players: Mpris.players ? Mpris.players.values : []
    onPlayersChanged: {
        if (players.length === 0 || selectedIndex >= players.length)
            selectedIndex = -1;
    }
    readonly property var activePlayer: {
        if (players.length === 0)
            return null;
        if (selectedIndex >= 0 && selectedIndex < players.length)
            return players[selectedIndex];
        for (let i = 0; i < players.length; i++) {
            if (players[i] && players[i].isPlaying)
                return players[i];
        }
        return players[0];
    }

    readonly property bool hasPlayer: activePlayer !== null
    readonly property bool isPlaying: hasPlayer && activePlayer.isPlaying
    readonly property string artUrl: hasPlayer && activePlayer.trackArtUrl ? activePlayer.trackArtUrl : ""
    readonly property string titleText: hasPlayer && activePlayer.trackTitle && activePlayer.trackTitle.length > 0
        ? activePlayer.trackTitle
        : (hasPlayer && activePlayer.identity ? activePlayer.identity : "Unknown Track")
    readonly property string artistText: {
        if (!hasPlayer) return "";
        if (activePlayer.trackArtist && activePlayer.trackArtist.length > 0)
            return activePlayer.trackArtist;
        if (activePlayer.trackAlbum && activePlayer.trackAlbum.length > 0)
            return activePlayer.trackAlbum;
        return activePlayer.identity || "";
    }
    readonly property real trackLength: hasPlayer && activePlayer.lengthSupported && activePlayer.length > 0
        ? activePlayer.length
        : 0
    readonly property bool canSeek: hasPlayer && activePlayer.canSeek && activePlayer.positionSupported && trackLength > 0

    onActivePlayerChanged: {
        _pendingSeekPos = -1;
        seekCommitTimer.stop();
        livePosition = (activePlayer !== null && activePlayer.positionSupported) ? activePlayer.position : 0;
    }

    Timer {
        id: seekCommitTimer
        interval: 80
        repeat: false
        onTriggered: {
            if (root._pendingSeekPos >= 0 && root.activePlayer && root.canSeek) {
                root.activePlayer.position = root._pendingSeekPos;
                root._pendingSeekPos = -1;
            }
        }
    }

    Connections {
        target: root.activePlayer
        ignoreUnknownSignals: true
        function onPositionChanged(): void {
            if (root.activePlayer && !seekBar.dragging)
                root.livePosition = root.activePlayer.position;
        }
        function onTrackChanged(): void {
            if (root.activePlayer)
                root.livePosition = root.activePlayer.positionSupported ? root.activePlayer.position : 0;
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.visible && root.isPlaying && root.hasPlayer && root.activePlayer.positionSupported && !seekBar.dragging
        onTriggered: {
            if (root.activePlayer)
                root.livePosition = root.activePlayer.position;
        }
    }

    function formatTime(secs: real): string {
        const s = Math.max(0, Math.floor(secs));
        const mins = Math.floor(s / 60);
        const rem = s % 60;
        return `${mins}:${String(rem).padStart(2, "0")}`;
    }

    function cyclePlayer(): void {
        if (players.length <= 1) return;
        const curIdx = players.indexOf(activePlayer);
        selectedIndex = (curIdx + 1) % players.length;
    }

    visible: cfg.showMediaCard
    hoverLift: true
    hoverEnabled: fx

    component MediaBtn: Rectangle {
        id: btnRoot
        property string glyph: ""
        property bool primary: false
        property bool activeEnabled: true
        signal clicked()

        readonly property bool hovered: btnMouse.containsMouse && activeEnabled && root.fx
        readonly property bool pressed: btnMouse.pressed && activeEnabled

        Layout.preferredWidth: primary ? 52 : 40
        Layout.preferredHeight: 40
        radius: height / 2
        opacity: activeEnabled ? 1.0 : 0.4
        border.width: 0
        color: primary
            ? Theme.accent
            : (hovered ? Theme.surfaceCardHover : Theme.surfaceElevated)
        scale: pressed ? 0.90 : (hovered ? 1.06 : 1.0)

        Behavior on scale {
            NumberAnimation {
                duration: btnRoot.pressed ? Theme.animFast : Theme.animNormal
                easing.type: btnRoot.pressed ? Easing.OutQuad : Easing.OutBack
                easing.overshoot: Theme.animSpringOvershoot
            }
        }
        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: btnRoot.primary ? Theme.textOnAccent : Theme.accent
            opacity: btnRoot.hovered && !btnRoot.pressed ? 0.10 : 0.0
            Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        }

        StyledText {
            anchors.centerIn: parent
            text: btnRoot.glyph
            mono: true
            font.pixelSize: btnRoot.primary ? 15 : 14
            color: btnRoot.primary
                ? Theme.textOnAccent
                : (btnRoot.hovered ? Theme.accent : Theme.textPrimary)
            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: btnRoot.activeEnabled
            cursorShape: btnRoot.activeEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: btnRoot.clicked()
        }
    }

    // Empty state
    Item {
        visible: !root.hasPlayer
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: emptyCol.implicitHeight

        ColumnLayout {
            id: emptyCol
            anchors.centerIn: parent
            width: parent.width
            spacing: Theme.spaceSm

            // Concentric acoustic disc
            Item {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 66
                Layout.preferredHeight: 66

                Rectangle {
                    anchors.centerIn: parent
                    width: root.cardHovered ? 66 : 60
                    height: width
                    radius: width / 2
                    color: Theme.withAlpha(Theme.accent, root.cardHovered ? 0.14 : 0.08)

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.animNormal
                            easing.type: Easing.OutBack
                            easing.overshoot: Theme.animSpringOvershoot
                        }
                    }
                    Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 46
                    height: 46
                    radius: 23
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.withAlpha(Theme.accent, 0.26) }
                        GradientStop { position: 1.0; color: Theme.withAlpha(Theme.accentAlt, 0.26) }
                    }
                    scale: root.cardHovered ? 1.08 : 1.0

                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animNormal
                            easing.type: Easing.OutBack
                            easing.overshoot: Theme.animSpringOvershoot
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: "\uf001"
                        mono: true
                        font.pixelSize: 18
                        color: root.cardHovered ? Theme.accentAlt : Theme.accent
                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }
                }
            }

            // Subtle symmetrical waveform bars
            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 4

                Repeater {
                    model: [8, 15, 20, 13, 18, 11, 7]

                    delegate: Rectangle {
                        required property int modelData
                        required property int index
                        width: 4
                        height: root.cardHovered ? Math.round(modelData * 1.25) : modelData
                        radius: 2
                        anchors.verticalCenter: parent.verticalCenter
                        color: index % 2 === 0
                            ? Theme.withAlpha(Theme.accent, root.cardHovered ? 0.72 : 0.40)
                            : Theme.withAlpha(Theme.accentAlt, root.cardHovered ? 0.72 : 0.36)

                        Behavior on height {
                            NumberAnimation {
                                duration: Theme.animationsOn ? (180 + index * 25) : 0
                                easing.type: Easing.OutBack
                                easing.overshoot: 1.3
                            }
                        }
                        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Nothing Playing"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: Theme.textPrimary
            }
        }
    }

    // Active player UI
    ColumnLayout {
        visible: root.hasPlayer
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Theme.spaceMd

        Item { Layout.fillHeight: true }

        // Top: Art + Track Info + Playback Controls
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            // Album art with fallback glyph
            ClippingRectangle {
                id: artFrame
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                Layout.alignment: Qt.AlignVCenter
                radius: Theme.radiusSm
                color: Theme.surfaceElevated
                scale: artMouse.pressed ? 0.94 : (artMouse.containsMouse && root.fx ? 1.05 : 1.0)

                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.4
                    }
                }

                StyledText {
                    visible: artImg.status !== Image.Ready
                    anchors.centerIn: parent
                    text: "\uf001"
                    mono: true
                    font.pixelSize: 20
                    color: Theme.accent
                }

                Image {
                    id: artImg
                    anchors.fill: parent
                    source: root.artUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                }

                MouseArea {
                    id: artMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: root.hasPlayer && root.activePlayer.canRaise ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (root.activePlayer && root.activePlayer.canRaise)
                            root.activePlayer.raise();
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
                spacing: 4

                // Player identity pill (click to cycle if >1 player)
                Rectangle {
                    visible: root.hasPlayer && Boolean(root.activePlayer.identity)
                    radius: Theme.radiusXs
                    color: playerMouse.containsMouse && root.players.length > 1 && root.fx
                        ? Theme.accentSoft
                        : Theme.surfaceElevated
                    implicitWidth: idRow.implicitWidth + 12
                    implicitHeight: 20

                    RowLayout {
                        id: idRow
                        anchors.centerIn: parent
                        spacing: 5

                        StyledText {
                            text: "\uf001"
                            mono: true
                            font.pixelSize: 10
                            color: Theme.accent
                        }

                        StyledText {
                            text: root.hasPlayer && root.activePlayer.identity ? root.activePlayer.identity : ""
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            color: Theme.textSecondary
                        }

                        StyledText {
                            visible: root.players.length > 1
                            text: `${root.players.indexOf(root.activePlayer) + 1}/${root.players.length}`
                            mono: true
                            font.pixelSize: 10
                            color: Theme.accent
                        }
                    }

                    MouseArea {
                        id: playerMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: root.players.length > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.cyclePlayer()
                    }
                }

                StyledText {
                    text: root.titleText
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    color: Theme.textPrimary
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                StyledText {
                    visible: root.artistText.length > 0
                    text: root.artistText
                    font.pixelSize: 12
                    color: Theme.textSecondary
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            // Playback controls in top-right area
            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.spaceSm

                MediaBtn {
                    glyph: "\uf048"
                    activeEnabled: root.hasPlayer && root.activePlayer.canGoPrevious
                    onClicked: root.activePlayer.previous()
                }

                MediaBtn {
                    glyph: root.isPlaying ? "\uf04c" : "\uf04b"
                    primary: true
                    activeEnabled: root.hasPlayer && (root.activePlayer.canTogglePlaying || root.activePlayer.canPlay || root.activePlayer.canPause)
                    onClicked: {
                        if (root.activePlayer.canTogglePlaying)
                            root.activePlayer.togglePlaying();
                        else if (root.isPlaying)
                            root.activePlayer.pause();
                        else
                            root.activePlayer.play();
                    }
                }

                MediaBtn {
                    glyph: "\uf051"
                    activeEnabled: root.hasPlayer && root.activePlayer.canGoNext
                    onClicked: root.activePlayer.next()
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Uniform 40px capsule seek bar + inline timestamps
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                visible: root.trackLength > 0
                text: root.formatTime(root.livePosition)
                mono: true
                font.pixelSize: 11
                font.weight: Font.Medium
                color: seekBar.dragging ? Theme.accent : Theme.textSecondary
                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
            }

            CapsuleBar {
                id: seekBar
                Layout.fillWidth: true
                from: 0
                to: Math.max(1, root.trackLength)
                value: root.livePosition
                showFill: root.trackLength > 0
                interactive: root.canSeek
                hoverEffects: root.fx
                barHeight: 40
                fillInset: 5
                hoverScale: 1.006
                dragScale: 1.015
                onDraggingChanged: {
                    if (!dragging && root._pendingSeekPos >= 0 && root.activePlayer && root.canSeek) {
                        seekCommitTimer.stop();
                        root.activePlayer.position = root._pendingSeekPos;
                        root._pendingSeekPos = -1;
                    }
                }
                onMoved: nextPos => {
                    root.livePosition = nextPos;
                    root._pendingSeekPos = nextPos;
                    if (!dragging) {
                        seekCommitTimer.stop();
                        if (root.activePlayer && root.canSeek) {
                            root.activePlayer.position = nextPos;
                            root._pendingSeekPos = -1;
                        }
                    } else if (!seekCommitTimer.running) {
                        seekCommitTimer.start();
                    }
                }
            }

            StyledText {
                visible: root.trackLength > 0
                text: root.formatTime(root.trackLength)
                mono: true
                font.pixelSize: 11
                font.weight: Font.Medium
                color: Theme.textMuted
            }
        }
    }
}

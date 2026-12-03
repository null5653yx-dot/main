pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../core"
import "../../../components"

ShellCard {
    id: root

    readonly property var cfg: Config.dashboard
    readonly property bool fx: cfg.hoverEffects

    SystemClock {
        id: sysClock
        enabled: root.visible
        precision: SystemClock.Minutes
    }

    readonly property int todayYear: sysClock.date.getFullYear()
    readonly property int todayMonth: sysClock.date.getMonth()
    readonly property int todayDay: sysClock.date.getDate()

    property int viewYear: todayYear
    property int viewMonth: todayMonth
    readonly property bool isCurrentMonth: viewYear === todayYear && viewMonth === todayMonth

    readonly property var weekdayLabels: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

    readonly property string monthTitle: Qt.formatDate(new Date(viewYear, viewMonth, 1), "MMMM yyyy")

    readonly property var dayCells: {
        const y = viewYear;
        const m = viewMonth;
        const firstWeekday = new Date(y, m, 1).getDay();
        const daysInMonth = new Date(y, m + 1, 0).getDate();
        const prevMonthDays = new Date(y, m, 0).getDate();

        const cells = [];
        for (let i = 0; i < 42; i++) {
            const offset = i - firstWeekday;
            if (offset < 0) {
                cells.push({
                    day: prevMonthDays + offset + 1,
                    monthOffset: -1,
                    inMonth: false,
                    isToday: false,
                    isWeekend: (i % 7 === 0 || i % 7 === 6)
                });
            } else if (offset >= daysInMonth) {
                cells.push({
                    day: offset - daysInMonth + 1,
                    monthOffset: 1,
                    inMonth: false,
                    isToday: false,
                    isWeekend: (i % 7 === 0 || i % 7 === 6)
                });
            } else {
                const d = offset + 1;
                cells.push({
                    day: d,
                    monthOffset: 0,
                    inMonth: true,
                    isToday: (y === todayYear && m === todayMonth && d === todayDay),
                    isWeekend: (i % 7 === 0 || i % 7 === 6)
                });
            }
        }
        return cells;
    }

    function stepMonth(delta: int): void {
        const next = new Date(viewYear, viewMonth + delta, 1);
        viewYear = next.getFullYear();
        viewMonth = next.getMonth();
    }

    function jumpToToday(): void {
        viewYear = todayYear;
        viewMonth = todayMonth;
    }

    onVisibleChanged: {
        if (visible)
            jumpToToday();
    }

    visible: cfg.showCalendarCard
    hoverLift: true
    hoverEnabled: fx

    component NavBtn: Rectangle {
        id: navRoot
        property string glyph: ""
        signal clicked()

        readonly property bool hovered: navMouse.containsMouse && root.fx
        readonly property bool pressed: navMouse.pressed

        Layout.preferredWidth: 34
        Layout.preferredHeight: 34
        radius: width / 2
        border.width: 0
        color: hovered ? Theme.surfaceCardHover : Theme.surfaceElevated
        scale: pressed ? 0.90 : (hovered ? 1.07 : 1.0)

        Behavior on scale {
            NumberAnimation {
                duration: navRoot.pressed ? Theme.animFast : Theme.animNormal
                easing.type: navRoot.pressed ? Easing.OutQuad : Easing.OutBack
                easing.overshoot: Theme.animSpringOvershoot
            }
        }
        Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }

        StyledText {
            anchors.centerIn: parent
            text: navRoot.glyph
            mono: true
            font.pixelSize: 13
            color: navRoot.hovered ? Theme.accent : Theme.textSecondary
            Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
        }

        MouseArea {
            id: navMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: navRoot.clicked()
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        // Header: Month/Year + Today button + Prev/Next
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            StyledText {
                text: root.monthTitle
                font.pixelSize: 18
                font.weight: Font.Bold
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            Rectangle {
                visible: !root.isCurrentMonth
                implicitWidth: todayTxt.implicitWidth + 16
                implicitHeight: 28
                radius: 14
                color: todayMouse.containsMouse ? Theme.accentSoft : Theme.surfaceElevated
                scale: todayMouse.pressed ? 0.93 : (todayMouse.containsMouse && root.fx ? 1.04 : 1.0)

                Behavior on color { ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                Behavior on scale { NumberAnimation { duration: todayMouse.pressed ? Theme.animFast : Theme.animNormal; easing.type: todayMouse.pressed ? Easing.OutQuad : Easing.OutBack; easing.overshoot: Theme.animSpringOvershoot } }

                StyledText {
                    id: todayTxt
                    anchors.centerIn: parent
                    text: "Today"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Theme.accent
                }

                MouseArea {
                    id: todayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.jumpToToday()
                }
            }

            NavBtn {
                glyph: "\uf053"
                onClicked: root.stepMonth(-1)
            }

            NavBtn {
                glyph: "\uf054"
                onClicked: root.stepMonth(1)
            }
        }

        // Weekday labels
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 6
            rowSpacing: 0

            Repeater {
                model: root.weekdayLabels

                delegate: StyledText {
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 26
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    mono: true
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: (index === 0 || index === 6) ? Theme.accentAlt : Theme.textMuted
                }
            }
        }

        // 6x7 Days grid
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 6
            rowSpacing: 6

            Repeater {
                model: root.dayCells

                delegate: Item {
                    id: dayCell
                    required property var modelData
                    readonly property bool hovered: dayMouse.containsMouse && root.fx

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 36

                    // Circular hover highlight (opacity fade avoids transparent-black RGB flash)
                    Rectangle {
                        visible: !dayCell.modelData.isToday
                        anchors.centerIn: parent
                        width: 36
                        height: 36
                        radius: 18
                        color: Theme.accentSoft
                        opacity: dayCell.hovered ? 1.0 : 0.0
                        scale: dayMouse.pressed ? 0.90 : (dayCell.hovered ? 1.04 : 0.88)

                        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuad } }
                        Behavior on scale {
                            NumberAnimation {
                                duration: dayMouse.pressed ? Theme.animFast : Theme.animNormal
                                easing.type: dayMouse.pressed ? Easing.OutQuad : Easing.OutBack
                                easing.overshoot: Theme.animSpringOvershoot
                            }
                        }
                    }

                    // Active gradient circle for today
                    Rectangle {
                        visible: dayCell.modelData.isToday
                        anchors.centerIn: parent
                        width: 36
                        height: 36
                        radius: 18
                        scale: dayMouse.pressed ? 0.92 : (dayCell.hovered ? 1.08 : 1.0)

                        Behavior on scale {
                            NumberAnimation {
                                duration: Theme.animNormal
                                easing.type: Easing.OutBack
                                easing.overshoot: Theme.animSpringOvershoot
                            }
                        }

                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: Theme.accent }
                            GradientStop { position: 1.0; color: Theme.accentAlt }
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: `${dayCell.modelData.day}`
                        mono: true
                        font.pixelSize: 14
                        font.weight: dayCell.modelData.isToday ? Font.Bold : Font.Medium
                        color: {
                            if (dayCell.modelData.isToday)
                                return Theme.textOnAccent;
                            if (!dayCell.modelData.inMonth)
                                return Theme.withAlpha(Theme.textMuted, 0.45);
                            if (dayCell.hovered)
                                return Theme.accent;
                            if (dayCell.modelData.isWeekend)
                                return Theme.textSecondary;
                            return Theme.textPrimary;
                        }
                    }

                    MouseArea {
                        id: dayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: !dayCell.modelData.inMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            if (!dayCell.modelData.inMonth)
                                root.stepMonth(dayCell.modelData.monthOffset);
                        }
                    }
                }
            }
        }
    }
}

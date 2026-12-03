pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Widgets
import "../../../core"
import "../../../components"

Rectangle {
    id: root

    property var itemData: null

    readonly property var app: itemData ? itemData.app : null
    readonly property bool isPinned: itemData ? Boolean(itemData.pinned) : false
    readonly property var actionsList: app && app.actions ? app.actions : []

    radius: Theme.radiusMd
    color: Theme.surfaceCardTranslucent
    border.width: 0

    Item {
        visible: root.app === null
        anchors.fill: parent

        StyledText {
            anchors.centerIn: parent
            text: "No matching application"
            font.pixelSize: 13
            color: Theme.textMuted
        }
    }

    ScrollView {
        visible: root.app !== null
        anchors.fill: parent
        anchors.margins: Theme.spaceLg
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        ScrollBar.vertical.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: parent.width
            spacing: Theme.spaceMd

            // Hero icon + name
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceMd

                Item {
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52

                    IconImage {
                        anchors.fill: parent
                        visible: root.app && root.app.iconSource.length > 0
                        source: root.app ? root.app.iconSource : ""
                        implicitSize: 52
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: !root.app || root.app.iconSource.length === 0
                        radius: Theme.radiusSm
                        color: Theme.surfaceElevated

                        StyledText {
                            anchors.centerIn: parent
                            text: root.app ? root.app.name.charAt(0).toUpperCase() : "?"
                            font.pixelSize: 22
                            font.weight: Font.Bold
                            color: Theme.accent
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    StyledText {
                        text: root.app ? root.app.name : ""
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        color: Theme.textPrimary
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    StyledText {
                        visible: root.app && root.app.genericName.length > 0
                        text: root.app ? root.app.genericName : ""
                        font.pixelSize: 12
                        color: Theme.accent
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    StyledText {
                        text: root.app ? root.app.id : ""
                        mono: true
                        font.pixelSize: 10
                        color: Theme.textMuted
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Description
            StyledText {
                visible: root.app && root.app.description.length > 0
                text: root.app ? root.app.description : ""
                font.pixelSize: 12
                color: Theme.textSecondary
                wrapMode: Text.WordWrap
                elide: Text.ElideNone
                Layout.fillWidth: true
            }

            // Categories
            Flow {
                visible: root.app && root.app.categories && root.app.categories.length > 0
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: root.app && root.app.categories ? root.app.categories.slice(0, 4) : []

                    delegate: Rectangle {
                        required property string modelData
                        implicitWidth: catTxt.implicitWidth + 14
                        implicitHeight: 22
                        radius: Theme.radiusXs
                        color: Theme.surfaceElevated

                        StyledText {
                            id: catTxt
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: 10
                            color: Theme.textSecondary
                        }
                    }
                }
            }

            // Primary Launch + Pin row
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm

                ShellButton {
                    Layout.fillWidth: true
                    variant: "primary"
                    iconGlyph: "\uf04b"
                    label: "Launch"
                    onClicked: {
                        if (root.app)
                            LauncherService.launchApp(root.app);
                    }
                }

                ShellButton {
                    iconGlyph: "\uf08d"
                    label: root.isPinned ? "Pinned" : "Pin"
                    active: root.isPinned
                    onClicked: {
                        if (root.app)
                            LauncherService.togglePin(root.app.id);
                    }
                }
            }

            // Desktop Sub-Actions
            ColumnLayout {
                visible: Config.launcher.showActions && root.actionsList.length > 0
                Layout.fillWidth: true
                spacing: 6

                StyledText {
                    text: "Actions"
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    color: Theme.textMuted
                }

                Repeater {
                    model: root.actionsList

                    delegate: Rectangle {
                        id: actionTile
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 34
                        radius: Theme.radiusXs
                        color: actionMouse.containsMouse ? Theme.accentSoft : Theme.surfaceElevated

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8

                            IconImage {
                                visible: actionTile.modelData.iconSource && actionTile.modelData.iconSource.length > 0
                                source: actionTile.modelData.iconSource || ""
                                implicitSize: 15
                                Layout.alignment: Qt.AlignVCenter
                            }

                            StyledText {
                                visible: !actionTile.modelData.iconSource || actionTile.modelData.iconSource.length === 0
                                text: "\uf054"
                                mono: true
                                font.pixelSize: 10
                                color: actionMouse.containsMouse ? Theme.accent : Theme.textMuted
                            }

                            StyledText {
                                text: actionTile.modelData.name
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: actionMouse.containsMouse ? Theme.accent : Theme.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: LauncherService.launchAction(root.app, actionTile.modelData)
                        }
                    }
                }
            }
        }
    }
}

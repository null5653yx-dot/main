pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core"

Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    property bool hoverLift: false
    property bool hoverEnabled: true
    property color hoverBorderColor: Theme.accent
    default property alias content: bodyColumn.data

    readonly property bool cardHovered: hoverLift && hoverEnabled && cardHover.hovered

    implicitHeight: mainColumn.implicitHeight + Theme.spaceLg * 2
    radius: Theme.radiusMd
    color: cardHovered ? Theme.surfaceCardHover : Theme.surfaceCardTranslucent
    border.width: cardHovered ? Theme.borderWidth : 0
    border.color: Theme.withAlpha(hoverBorderColor, 0.85)
    scale: cardHovered ? 1.008 : 1.0

    Behavior on scale {
        enabled: root.hoverLift
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutBack
            easing.overshoot: Theme.animSpringOvershoot
        }
    }
    Behavior on color { enabled: root.hoverLift; ColorAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuad } }
    Behavior on border.width { enabled: root.hoverLift; NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
    Behavior on border.color { enabled: root.hoverLift; ColorAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuad } }

    HoverHandler {
        id: cardHover
        enabled: root.hoverLift && root.hoverEnabled
    }

    ColumnLayout {
        id: mainColumn
        anchors.fill: parent
        anchors.margins: Theme.spaceLg
        spacing: Theme.spaceMd

        ColumnLayout {
            visible: root.title.length > 0 || root.subtitle.length > 0
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                visible: root.title.length > 0
                text: root.title
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            StyledText {
                visible: root.subtitle.length > 0
                text: root.subtitle
                font.pixelSize: 12
                color: Theme.textSecondary
                wrapMode: Text.WordWrap
                elide: Text.ElideNone
                Layout.fillWidth: true
            }
        }

        ColumnLayout {
            id: bodyColumn
            Layout.fillWidth: true
            spacing: Theme.spaceMd
        }
    }
}

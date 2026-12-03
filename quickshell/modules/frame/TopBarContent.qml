pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../core"
import "../widgets"

Item {
    id: root

    // Modular 3-zone container with centered active window that never clips side zones.
    Item {
        id: topArea
        anchors.fill: parent
        anchors.leftMargin: Theme.spaceMd
        anchors.rightMargin: Theme.spaceMd

        RowLayout {
            id: leftZone
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spaceSm

            Workspaces { Layout.alignment: Qt.AlignVCenter }
        }

        RowLayout {
            id: rightZone
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spaceSm

            SystemTray { Layout.alignment: Qt.AlignVCenter }
            Brightness { Layout.alignment: Qt.AlignVCenter }
            Volume { Layout.alignment: Qt.AlignVCenter }
            Battery { Layout.alignment: Qt.AlignVCenter }
            Clock { Layout.alignment: Qt.AlignVCenter }
        }

        Item {
            id: centerZone
            readonly property real leftLimit: leftZone.x + leftZone.width + Theme.spaceMd
            readonly property real rightLimit: rightZone.x - Theme.spaceMd
            readonly property real availableBetween: Math.max(0, rightLimit - leftLimit)

            visible: availableBetween > 0 && activeWin.visible
            clip: true
            width: Math.min(activeWin.implicitWidth, availableBetween)
            height: activeWin.implicitHeight
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(leftLimit, Math.min(rightLimit - width, (topArea.width - width) / 2))

            ActiveWindow {
                id: activeWin
                anchors.centerIn: parent
                width: parent.width
                height: implicitHeight
            }
        }
    }
}

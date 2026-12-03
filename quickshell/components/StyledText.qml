pragma ComponentBehavior: Bound

import QtQuick
import "../core"

Text {
    id: root

    property bool mono: false

    font.family: mono ? Theme.fontMono : Theme.fontSans
    font.pixelSize: 13
    color: Theme.textPrimary
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
}

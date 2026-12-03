pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Region {
    id: root

    required property real frameWidth
    required property real frameHeight
    required property real innerX
    required property real innerY
    required property real innerWidth
    required property real innerHeight
    required property real filletRadius

    x: 0
    y: 0
    width: frameWidth
    height: frameHeight

    Region {
        x: root.innerX
        y: root.innerY
        width: root.innerWidth
        height: root.innerHeight
        radius: root.filletRadius
        intersection: Intersection.Subtract
    }
}

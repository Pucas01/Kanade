
import QtQuick

Rectangle {
    id: ring

    property Item target: parent
    property real targetRadius: 0
    property bool inward: false
    readonly property real outset: inward ? 0 : Theme.focusRingOutset

    x: (target && target !== parent ? target.x : 0) - outset
    y: (target && target !== parent ? target.y : 0) - outset
    width: (target ? target.width : 0) + outset * 2
    height: (target ? target.height : 0) + outset * 2
    radius: Theme.shapeInside(targetRadius, -outset)
    color: "transparent"
    border.width: Theme.focusRingWidth
    border.color: Theme.focusRing
}

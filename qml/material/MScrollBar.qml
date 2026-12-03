import QtQuick
import QtQuick.Templates as T

T.ScrollBar {
    id: bar

    readonly property real trackLength: orientation === Qt.Vertical ? height : width

    implicitWidth: orientation === Qt.Vertical ? 8 : 48
    implicitHeight: orientation === Qt.Vertical ? 48 : 8
    padding: 2
    minimumSize: trackLength > 0 ? Math.min(1, 24 / trackLength) : 0.08
    active: true
    policy: T.ScrollBar.AsNeeded
    visible: size < 1
    background: null

    contentItem: Rectangle {
        implicitWidth: 4
        implicitHeight: 4
        radius: Theme.shapeFull(4)
        color: bar.pressed ? Theme.primary : Theme.outline
        opacity: bar.hovered || bar.pressed ? 1 : 0.7
    }

}

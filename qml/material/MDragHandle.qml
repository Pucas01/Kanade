
import QtQuick

Item {
    id: handle

    property bool pressed: false
    property bool dragging: false
    readonly property bool held: pressed || dragging

    implicitWidth: 24
    implicitHeight: 52

    Rectangle {
        objectName: "dragHandleGrip"
        anchors.centerIn: parent
        width: handle.held ? 12 : 4
        height: handle.held ? 52 : 48
        radius: handle.held ? Theme.shapeMedium : Theme.shapeFull(width)
        color: handle.held ? Theme.text : Theme.outline

        Behavior on width {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

        Behavior on height {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

        Behavior on radius {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

        Behavior on color {
            ColorAnimation {
                duration: Theme.springFastEffectsMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastEffects
            }

        }

    }

}

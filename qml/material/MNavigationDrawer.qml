
import QtQuick
import QtQuick.Controls

Popup {
    id: drawer

    default property alias content: body.data

    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    x: 0
    y: 0
    width: Math.min(360, parent ? parent.width - 56 : 360)
    height: parent ? parent.height : 0
    padding: 12

    Overlay.modal: Rectangle {
        color: Theme.scrimColor()
    }

    background: Rectangle {
        objectName: "drawerSurface"
        color: Theme.surfaceLow
        topRightRadius: Theme.shapeLarge
        bottomRightRadius: Theme.shapeLarge

        MElevation {
            anchors.fill: parent
            radius: Theme.shapeLarge
            level: 1
        }

    }

    contentItem: Item {
        id: body
    }

    enter: Transition {
        NumberAnimation {
            property: "x"
            from: -drawer.width
            to: 0
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

    exit: Transition {
        NumberAnimation {
            property: "x"
            to: -drawer.width
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

}

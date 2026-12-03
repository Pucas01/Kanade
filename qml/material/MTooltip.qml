
import QtQuick
import QtQuick.Controls

ToolTip {
    id: tip

    leftPadding: 8
    rightPadding: 8
    topPadding: 4
    bottomPadding: 4
    implicitWidth: Math.max(40, Math.min(200, contentItem.implicitWidth + leftPadding + rightPadding))
    implicitHeight: Math.max(24, contentItem.implicitHeight + topPadding + bottomPadding)

    contentItem: KanadeText {
        text: tip.text
        font.pixelSize: Theme.bodySmall
        color: Theme.inverseSurfaceText
        wrapMode: Text.Wrap
    }

    background: Rectangle {
        objectName: "tooltipContainer"
        color: Theme.inverseSurface
        radius: Theme.shapeExtraSmall
    }

    enter: Transition {
        NumberAnimation {
            property: "scale"
            from: 0.8
            to: 1
            duration: Theme.springFastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastSpatial
        }

        NumberAnimation {
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

    exit: Transition {
        NumberAnimation {
            property: "scale"
            to: 0.8
            duration: Theme.springFastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastSpatial
        }

        NumberAnimation {
            property: "opacity"
            to: 0
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

}

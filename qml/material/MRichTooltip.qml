
import QtQuick
import QtQuick.Controls

ToolTip {
    id: tip

    property string subhead: ""
    property string supporting: ""
    property string actionText: ""
    readonly property real textWidth: 320 - padding * 2

    signal actionTriggered()

    delay: 500
    timeout: -1
    padding: 16
    implicitWidth: Math.min(320, Math.max(40, bodyColumn.implicitWidth + padding * 2))
    Accessible.role: Accessible.ToolTip
    Accessible.name: subhead
    Accessible.description: supporting

    contentItem: Column {
        id: bodyColumn

        spacing: 4

        KanadeText {
            objectName: "richTooltipSubhead"
            visible: tip.subhead.length > 0
            width: Math.min(tip.textWidth, implicitWidth)
            text: tip.subhead
            color: Theme.muted
            font.pixelSize: Theme.titleSmall
            typeRole: "titleSmall"
            wrapMode: Text.Wrap
        }

        KanadeText {
            objectName: "richTooltipBody"
            visible: tip.supporting.length > 0
            width: Math.min(tip.textWidth, implicitWidth)
            text: tip.supporting
            color: Theme.muted
            font.pixelSize: Theme.bodyMedium
            wrapMode: Text.Wrap
        }

        MButton {
            objectName: "richTooltipAction"
            visible: tip.actionText.length > 0
            text: tip.actionText
            ink: Theme.primary
            contentInset: 0
            leftAligned: true
            implicitWidth: Math.max(48, contentWidth)
            onClicked: {
                tip.actionTriggered();
                tip.close();
            }
        }

    }

    background: Rectangle {
        color: Theme.container
        radius: Theme.shapeMedium

        MElevation {
            anchors.fill: parent
            radius: parent.radius
            level: 2
        }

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

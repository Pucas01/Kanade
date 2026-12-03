
import QtQuick
import QtQuick.Controls

AbstractButton {
    id: control

    property bool presentational: false
    readonly property bool dimmed: !enabled && !presentational
    readonly property color mark: dimmed ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledContentOpacity) : checked ? Theme.primary : Theme.muted

    function syncMark(animate) {
        markDraw.stop();
        if (checked && animate && app.motion)
            markDraw.start();
        else
            markReveal.width = checked ? Theme.checkboxSize : 0;
    }

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitWidth: Theme.selectionTarget
    implicitHeight: Theme.selectionTarget
    Accessible.role: Accessible.CheckBox
    Accessible.checked: checked
    onCheckedChanged: syncMark(true)
    Component.onCompleted: syncMark(false)

    background: Item {
        Rectangle {
            objectName: "checkboxStateLayer"
            anchors.centerIn: parent
            width: Theme.selectionStateLayer
            height: width
            radius: Theme.shapeFull(width)
            color: control.checked ? Theme.primary : Theme.text
            opacity: control.down ? Theme.pressedOpacity : control.visualFocus ? Theme.focusOpacity : control.hovered ? Theme.hoverOpacity : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        Rectangle {
            objectName: "checkboxFocusRing"
            anchors.centerIn: parent
            width: 44
            height: width
            radius: Theme.shapeFull(width)
            color: "transparent"
            border.width: Theme.focusRingWidth
            border.color: Theme.focusRing
            visible: control.visualFocus
        }

    }

    contentItem: Item {
        Rectangle {
            objectName: "checkboxBox"
            anchors.centerIn: parent
            width: Theme.checkboxSize
            height: width
            radius: Theme.checkboxCorner
            color: control.checked ? control.mark : "transparent"
            border.width: control.checked ? 0 : 2
            border.color: control.mark

            Item {
                id: markReveal

                objectName: "checkboxMarkReveal"
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height
                clip: true
                width: 0

                NumberAnimation {
                    id: markDraw

                    objectName: "checkboxMarkDraw"
                    target: markReveal
                    property: "width"
                    from: 0
                    to: Theme.checkboxSize
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

                Icon {
                    objectName: "checkboxMark"
                    name: "check"
                    size: Theme.checkboxSize
                    ink: control.dimmed ? Theme.surface : Theme.primaryText
                    visible: control.checked
                }

            }

            Behavior on color {
                enabled: app.motion

                ColorAnimation {
                    duration: control.checked ? Theme.springEffectsMs : Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: control.checked ? Theme.springEffects : Theme.springFastEffects
                }

            }

        }

    }

}


import QtQuick
import QtQuick.Controls

AbstractButton {
    id: control

    property bool presentational: false
    readonly property bool dimmed: !enabled && !presentational
    readonly property color mark: dimmed ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledContentOpacity) : checked ? Theme.primary : Theme.muted

    checkable: true
    autoExclusive: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitWidth: Theme.selectionTarget
    implicitHeight: Theme.selectionTarget
    Accessible.role: Accessible.RadioButton
    Accessible.checked: checked

    background: Item {
        Rectangle {
            objectName: "radioStateLayer"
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
            objectName: "radioFocusRing"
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
            objectName: "radioRing"
            anchors.centerIn: parent
            width: Theme.radioSize
            height: width
            radius: Theme.shapeFull(width)
            color: "transparent"
            border.width: 2
            border.color: control.mark

            Rectangle {
                objectName: "radioDot"
                anchors.centerIn: parent
                width: control.checked ? Theme.radioSize / 2 : 0
                height: width
                radius: Theme.shapeFull(width)
                color: control.mark

                Behavior on color {
                    enabled: app.motion && control.enabled

                    ColorAnimation {
                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

                Behavior on width {
                    enabled: app.motion

                    NumberAnimation {
                        id: radioDotSpring

                        objectName: "radioDotSpring"
                        duration: Theme.springFastSpatialMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springFastSpatial
                    }

                }

            }

            Behavior on border.color {
                enabled: app.motion && control.enabled

                ColorAnimation {
                    duration: Theme.springEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springEffects
                }

            }

        }

    }

}

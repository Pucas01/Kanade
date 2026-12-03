import QtQuick
import QtQuick.Controls

Switch {
    id: control

    property string hint: ""
    readonly property bool dimmed: !enabled

    implicitHeight: Math.max(48, label.implicitHeight + 16)
    leftPadding: 0
    rightPadding: 0
    hoverEnabled: true

    Loader {
        active: control.hint.length > 0

        sourceComponent: MRichTooltip {
            objectName: "settingHint"
            parent: control
            visible: control.hovered || control.activeFocus
            x: 0
            y: control.height
            subhead: control.text
            supporting: control.hint
        }

    }

    indicator: Rectangle {
        objectName: "switchTrack"
        implicitWidth: 52
        implicitHeight: 32
        x: control.width - control.rightPadding - width
        y: (control.height - height) / 2
        radius: Theme.shapeLarge
        color: control.dimmed ? (control.checked ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledSurfaceOpacity) : Qt.rgba(Theme.highest.r, Theme.highest.g, Theme.highest.b, Theme.disabledSurfaceOpacity)) : control.checked ? Theme.primary : Theme.highest
        border.width: control.checked ? 0 : 2
        border.color: control.dimmed ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledSurfaceOpacity) : Theme.outline

        MFocusRing {
            objectName: "switchFocusRing"
            targetRadius: parent.radius
            visible: control.visualFocus
        }

        Rectangle {
            x: (control.checked ? 36 : 16) - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            radius: Theme.shapeLargeIncreased
            color: control.checked ? Theme.primary : Theme.text
            opacity: control.down || control.visualFocus ? Theme.pressedOpacity : control.hovered ? Theme.hoverOpacity : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        Rectangle {
            readonly property bool engaged: control.down || control.visualFocus || control.hovered

            objectName: "switchHandle"
            x: (control.checked ? 36 : 16) - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: control.down ? 28 : control.checked ? 24 : 16
            height: width
            radius: width / 2
            color: control.dimmed ? (control.checked ? Theme.surface : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledContentOpacity)) : control.checked ? (engaged ? Theme.primaryContainer : Theme.primaryText) : engaged ? Theme.muted : Theme.outline

            Behavior on color {
                enabled: app.motion

                ColorAnimation {
                    duration: Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastEffects
                }

            }

            Behavior on x {
                enabled: app.motion

                NumberAnimation {
                    duration: Theme.springFastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastSpatial
                }

            }

            Behavior on width {
                NumberAnimation {
                    id: switchThumbSpring

                    objectName: "switchThumbSpring"
                    duration: Theme.springFastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastSpatial
                }

            }

        }

        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

        }

    }

    contentItem: KanadeText {
        id: label

        opacity: control.dimmed ? Theme.disabledContentOpacity : 1
        text: control.text
        rightPadding: 68
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
        font.pixelSize: Theme.bodyLarge
    }

}


import QtQuick
import QtQuick.Controls
import "../material"

Slider {
    id: slider

    readonly property bool handlesArrowKeys: true
    property string valueLabel: ""
    property string size: "xsmall"
    readonly property real trackHeight: Theme.sliderTrack[size]
    readonly property real fullHandle: Theme.sliderHandleHeight[size]
    readonly property real handleHeight: Math.min(fullHandle, height)
    readonly property real thumbCenter: visualPosition * (availableWidth - Theme.sliderHandle) + Theme.sliderHandle / 2
    readonly property real trackEnd: availableWidth - Theme.sliderStop - Theme.sliderGap

    implicitHeight: fullHandle

    ToolTip {
        objectName: "sliderValueLabel"
        visible: slider.valueLabel.length > 0 && (slider.pressed || slider.visualFocus)
        delay: 0
        timeout: -1
        x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
        y: -height - 12
        padding: 8

        contentItem: KanadeText {
            objectName: "sliderValueText"
            text: slider.valueLabel
            color: Theme.inverseSurfaceText
            font.pixelSize: Theme.labelLarge
            labelRole: true
        }

        background: Rectangle {
            color: Theme.inverseSurface
            radius: Theme.shapeFull(height)
        }

    }

    background: Item {
        x: slider.leftPadding
        y: slider.topPadding + (slider.availableHeight - height) / 2
        width: slider.availableWidth
        height: slider.trackHeight

        Rectangle {
            objectName: "sliderActiveTrack"
            width: Math.max(0, slider.thumbCenter - Theme.sliderHandle / 2 - Theme.sliderGap)
            height: parent.height
            radius: Theme.shapeFull(height)
            topRightRadius: 2
            bottomRightRadius: 2
            color: slider.enabled ? Theme.primary : Theme.sliderQuiet(Theme.disabledContentOpacity)
        }

        Rectangle {
            objectName: "sliderInactiveTrack"
            x: Math.min(parent.width, slider.thumbCenter + Theme.sliderHandle / 2 + Theme.sliderGap)
            width: parent.width - x
            height: parent.height
            radius: Theme.shapeFull(height)
            topLeftRadius: 2
            bottomLeftRadius: 2
            color: slider.enabled ? Theme.secondaryContainer : Theme.sliderQuiet(Theme.disabledTrackOpacity)
        }

        Rectangle {
            objectName: "sliderStop"
            x: slider.trackEnd
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.sliderStop
            height: Theme.sliderStop
            radius: Theme.shapeFull(height)
            color: slider.enabled ? Theme.primary : Theme.sliderQuiet(Theme.disabledContentOpacity)
            visible: slider.thumbCenter + Theme.sliderHandle / 2 + Theme.sliderGap < slider.trackEnd
        }

    }

    handle: Item {
        x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - Theme.sliderHandle)
        y: slider.topPadding + (slider.availableHeight - height) / 2
        width: Theme.sliderHandle
        height: slider.handleHeight

        Rectangle {
            objectName: "sliderHandle"
            anchors.centerIn: parent
            width: slider.pressed || slider.visualFocus ? Theme.sliderHandlePressed : Theme.sliderHandle
            height: parent.height
            radius: Theme.shapeFull(width)
            color: slider.enabled ? Theme.primary : Theme.sliderQuiet(Theme.disabledContentOpacity)

            Behavior on width {
                enabled: app.motion

                NumberAnimation {
                    duration: Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastEffects
                }

            }

        }

        MFocusRing {
            objectName: "sliderFocusRing"
            targetRadius: Theme.shapeFull(parent.width)
            visible: slider.visualFocus
        }

    }

}


import QtQuick
import QtQuick.Controls

AbstractButton {
    id: control

    property bool selected: false
    property bool selectable: true
    property string variant: "filter"
    readonly property bool removable: variant === "input"
    property string symbol: ""
    readonly property bool leads: symbol.length > 0 || (selectable && selected)
    readonly property real leadRoom: leads ? 8 + Theme.chipIcon + 8 : removable ? 4 + 8 : 16
    readonly property real trailRoom: removable ? 8 + Theme.chipIcon + 8 : 16
    readonly property bool dimmed: !enabled

    signal removed()

    implicitWidth: leadRoom + label.implicitWidth + trailRoom
    implicitHeight: Theme.selectionTarget
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    Accessible.role: selectable ? Accessible.CheckBox : Accessible.Button
    Accessible.checkable: selectable
    Accessible.checked: selected

    background: Rectangle {
        y: (control.height - Theme.chipHeight) / 2
        height: Theme.chipHeight
        radius: Theme.shapeSmall
        color: control.dimmed && control.selected ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledSurfaceOpacity) : control.selected ? Theme.secondaryContainer : Theme.clear(Theme.secondaryContainer)
        border.width: control.selected ? 0 : 1
        border.color: control.dimmed ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledSurfaceOpacity) : Theme.outlineVariant

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: control.selected ? Theme.secondaryContainerText : Theme.muted
            opacity: control.down || control.visualFocus ? Theme.pressedOpacity : control.hovered ? Theme.hoverOpacity : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        MFocusRing {
            objectName: "chipFocusRing"
            targetRadius: parent.radius
            visible: control.visualFocus
        }

        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

        }

    }

    contentItem: Item {
        opacity: control.dimmed ? Theme.disabledContentOpacity : 1

        Icon {
            x: 8
            size: Theme.chipIcon
            anchors.verticalCenter: parent.verticalCenter
            besideText: Theme.labelLarge
            name: control.symbol.length ? control.symbol : "check"
            visible: control.leads
            ink: control.selected ? Theme.secondaryContainerText : Theme.primary
        }

        KanadeText {
            id: label

            x: control.leads || control.removable ? control.leadRoom : (parent.width - implicitWidth) / 2
            text: control.text
            font.pixelSize: Theme.labelLarge
            labelRole: true
            color: control.selected ? Theme.secondaryContainerText : Theme.muted
            anchors.verticalCenter: parent.verticalCenter

            Behavior on x {
                NumberAnimation {
                    duration: Theme.springFastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastSpatial
                }

            }

        }

        AbstractButton {
            id: removeAction

            objectName: "chipRemove"
            visible: control.removable
            width: control.trailRoom
            height: parent.height
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            z: 1
            focusPolicy: Qt.StrongFocus
            Accessible.name: "Remove " + control.text
            onClicked: control.removed()

            contentItem: Item {
                Icon {
                    id: removeIcon

                    anchors.centerIn: parent
                    name: "close"
                    size: Theme.chipIcon
                    ink: control.selected ? Theme.secondaryContainerText : Theme.muted
                }

                Rectangle {
                    objectName: "chipRemoveFocusRing"
                    anchors.centerIn: removeIcon
                    width: removeIcon.width + Theme.focusRingOutset * 2
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border.width: Theme.focusRingWidth
                    border.color: Theme.focusRing
                    visible: removeAction.visualFocus
                }

            }

        }

    }

}

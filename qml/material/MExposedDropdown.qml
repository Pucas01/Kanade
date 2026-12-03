
import QtQuick
import QtQuick.Controls

Item {
    id: control

    property var options: []
    property var value
    property string label: ""
    readonly property string currentLabel: {
        for (let i = 0; i < options.length; ++i) if (options[i].key === value) {
            return options[i].label;
        }
        return "";
    }
    readonly property bool open: menu.visible
    readonly property bool menuOpen: menu.visible
    property string fieldName: "dropdownField"
    property color labelSurface: Theme.surfaceLow

    signal chosen(var key)

    implicitWidth: Math.max(160, metrics.advanceWidth(currentLabel) + 88)
    implicitHeight: 56

    FontMetrics {
        id: metrics

        font.family: Theme.fontFamily
        font.pixelSize: Theme.bodyLarge
    }

    AbstractButton {
        id: field

        objectName: control.fieldName
        anchors.fill: parent
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        text: control.currentLabel
        Accessible.role: Accessible.ComboBox
        Accessible.name: control.label
        Accessible.description: control.currentLabel
        Accessible.onPressAction: field.clicked()
        onClicked: menu.opened ? menu.close() : menu.popup(control, 0, control.height + 4)

        MFocusRing {
            objectName: "dropdownFocusRing"
            target: field
            targetRadius: Theme.shapeExtraSmall
            visible: field.visualFocus
        }

        background: Rectangle {
            radius: Theme.shapeExtraSmall
            color: "transparent"
            border.width: field.activeFocus || control.open ? 2 : 1
            border.color: field.activeFocus || control.open ? Theme.primary : Theme.outline

            Behavior on border.color {
                ColorAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        contentItem: Item {
            KanadeText {
                objectName: "dropdownValue"
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 52
                text: control.currentLabel
                font.pixelSize: Theme.bodyLarge
                elide: Text.ElideRight
            }

            Icon {
                objectName: "dropdownChevron"
                name: "chevron"
                size: 20
                ink: Theme.muted
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                rotation: control.open ? 270 : 90

                Behavior on rotation {
                    enabled: app.motion

                    NumberAnimation {
                        duration: Theme.springFastEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springFastEffects
                    }

                }

            }

        }

    }

    KanadeText {
        objectName: "dropdownLabel"
        visible: control.label.length > 0
        x: 16
        y: -height / 2
        text: control.label
        font.pixelSize: Theme.labelMedium
        color: field.activeFocus || control.open ? Theme.primary : Theme.muted

        Rectangle {
            objectName: "dropdownLabelMask"
            anchors.fill: parent
            anchors.leftMargin: -4
            anchors.rightMargin: -4
            color: control.labelSurface
            z: -1
        }

    }

    MMenu {
        id: menu

        objectName: "dropdownMenu"
        width: Math.max(control.width, 180)

        Repeater {
            model: control.options

            delegate: MMenuItem {
                required property var modelData

                objectName: modelData.name || ("dropdown_" + modelData.key)
                text: modelData.label
                checkable: true
                checked: control.value === modelData.key
                onTriggered: control.chosen(modelData.key)
            }

        }

    }

}

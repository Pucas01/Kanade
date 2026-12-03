
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: group

    property var options: []
    property var value
    property string accessibleName: ""
    readonly property real expandedRatio: 0.15
    readonly property int pressedIndex: {
        for (let i = 0; i < segments.count; ++i) {
            const item = segments.itemAt(i);
            if (item && item.down)
                return i;

        }
        return -1;
    }
    readonly property real segmentWidth: Math.max(76, ...options.map((option) => {
        return metrics.advanceWidth(option.label) + 52;
    }))
    readonly property real gap: 2
    readonly property real evenWidth: (width - gap * Math.max(0, options.length - 1)) / Math.max(1, options.length)
    readonly property real expansion: pressedIndex >= 0 ? evenWidth * expandedRatio : 0
    readonly property real donation: options.length > 1 ? expansion / (options.length - 1) : 0

    signal chosen(var value)

    implicitWidth: segmentWidth * options.length
    implicitHeight: 48
    Layout.minimumHeight: implicitHeight
    Layout.minimumWidth: Math.min(implicitWidth, Math.max(1, options.length) * Math.max(40, Theme.minimumTarget))
    Accessible.role: Accessible.Grouping
    Accessible.name: accessibleName

    FontMetrics {
        id: metrics

        font.family: Theme.fontFamily
        font.pixelSize: Theme.labelLarge
        font.weight: Font.Medium
    }

    Row {
        anchors.fill: parent
        spacing: group.gap

        Repeater {
            id: segments

            model: group.options

            AbstractButton {
                id: button

                required property var modelData
                required property int index
                readonly property bool selected: group.value === modelData.key
                readonly property bool leading: index === 0
                readonly property bool trailing: index === segments.count - 1

                function move(offset) {
                    const next = segments.itemAt((index + offset + segments.count) % segments.count);
                    next.forceActiveFocus(Qt.TabFocusReason);
                    group.chosen(next.modelData.key);
                }

                objectName: modelData.name || ""
                text: modelData.label
                width: group.evenWidth + (group.pressedIndex === index ? group.expansion : -group.donation)
                height: 48
                hoverEnabled: true
                focusPolicy: selected ? Qt.StrongFocus : Qt.ClickFocus
                Accessible.role: Accessible.RadioButton
                Accessible.name: text
                Accessible.checkable: true
                Accessible.checked: selected
                onClicked: group.chosen(modelData.key)
                Keys.onLeftPressed: move(mirrored ? 1 : -1)
                Keys.onRightPressed: move(mirrored ? -1 : 1)
                Keys.onReturnPressed: clicked()
                Keys.onEnterPressed: clicked()

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: Theme.shapeSmall
                    color: "transparent"
                    border.width: Theme.focusRingWidth
                    border.color: Theme.focusRing
                    visible: button.visualFocus
                }

                Behavior on width {
                    enabled: app.motion

                    NumberAnimation {
                        duration: Theme.springFastSpatialMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springFastSpatial
                    }

                }

                background: Rectangle {
                    readonly property real outer: button.selected ? Theme.shapeFull(height) : button.leading || button.trailing ? Theme.shapeFull(height) : Theme.shapeSmall
                    readonly property real inner: button.selected ? Theme.shapeFull(height) : button.down ? Theme.shapeExtraSmall : Theme.shapeSmall

                    objectName: "segmentBackground"
                    y: 4
                    height: 40
                    topLeftRadius: button.leading ? outer : inner
                    bottomLeftRadius: topLeftRadius
                    topRightRadius: button.trailing ? outer : inner
                    bottomRightRadius: topRightRadius
                    color: button.selected ? Theme.primary : Theme.container
                    border.width: 0

                    Rectangle {
                        anchors.fill: parent
                        topLeftRadius: parent.topLeftRadius
                        bottomLeftRadius: parent.bottomLeftRadius
                        topRightRadius: parent.topRightRadius
                        bottomRightRadius: parent.bottomRightRadius
                        color: button.selected ? Theme.primaryText : Theme.muted
                        opacity: button.down || button.visualFocus ? Theme.pressedOpacity : button.hovered ? Theme.hoverOpacity : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.fast
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.fastEffectsCurve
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

                    Behavior on topLeftRadius {
                        enabled: app.motion

                        NumberAnimation {
                            id: segmentShapeSpring

                            objectName: "segmentShapeSpring"
                            duration: Theme.springFastSpatialMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastSpatial
                        }

                    }

                    Behavior on topRightRadius {
                        enabled: app.motion

                        NumberAnimation {
                            duration: Theme.springFastSpatialMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastSpatial
                        }

                    }

                }

                contentItem: Item {
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        x: (parent.width - width) / 2 + Theme.opticalShift(button.leading && !button.selected ? Theme.shapeFull(40) : Theme.shapeSmall, button.trailing && !button.selected ? Theme.shapeFull(40) : Theme.shapeSmall)
                        spacing: 8

                        KanadeText {
                            text: button.text
                            font.pixelSize: Theme.labelLarge
                            labelRole: true
                            color: button.selected ? Theme.primaryText : Theme.muted
                            elide: Text.ElideRight
                            width: Math.min(implicitWidth, button.width - 24)
                        }

                    }

                }

            }

        }

    }

}

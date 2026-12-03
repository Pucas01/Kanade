
import QtQuick
import QtQuick.Controls

Item {
    id: control

    property string text: ""
    property string symbol: ""
    property bool filled: true
    property bool tonal: false
    property alias menu: menuLoader.sourceComponent
    property bool menuOpen: false
    readonly property real unit: 40
    readonly property real target: Math.max(Theme.minimumTarget, unit)
    readonly property real leadingSpace: 16
    readonly property real trailingSpace: 12
    readonly property real chevronSpace: 13
    readonly property real chevronSize: 22
    readonly property real outer: Theme.shapeFull(unit)
    readonly property real inner: Theme.shapeExtraSmall
    readonly property real innerPressed: Theme.shapeMedium
    readonly property real iconSize: 20

    signal clicked()

    objectName: "splitButton"
    implicitWidth: pair.implicitWidth
    implicitHeight: target

    Row {
        id: pair

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        height: control.unit
        spacing: 2

        AbstractButton {
            id: action

            readonly property color ink: control.filled ? Theme.primaryText : Theme.primary

            objectName: "splitButtonAction"
            height: control.unit
            implicitWidth: label.implicitWidth + (control.symbol.length ? control.iconSize + 8 : 0) + control.leadingSpace + control.trailingSpace
            hoverEnabled: true
            focusPolicy: Qt.StrongFocus
            text: control.text
            Accessible.name: control.text
            onClicked: control.clicked()

            background: Rectangle {
                color: control.filled ? Theme.primary : control.tonal ? Theme.high : Theme.clear(Theme.high)
                topLeftRadius: control.outer
                bottomLeftRadius: control.outer
                topRightRadius: action.down ? control.innerPressed : control.inner
                bottomRightRadius: topRightRadius
                border.width: control.filled || control.tonal ? 0 : 1
                border.color: Theme.outlineVariant

                Rectangle {
                    anchors.fill: parent
                    topLeftRadius: parent.topLeftRadius
                    bottomLeftRadius: parent.bottomLeftRadius
                    topRightRadius: parent.topRightRadius
                    bottomRightRadius: parent.bottomRightRadius
                    color: control.filled ? Theme.primaryText : Theme.primary
                    opacity: action.down || action.visualFocus ? Theme.pressedOpacity : action.hovered ? Theme.hoverOpacity : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.springFastEffectsMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastEffects
                        }

                    }

                }

                Rectangle {
                    objectName: "splitActionFocusRing"
                    x: -Theme.focusRingOutset
                    y: -Theme.focusRingOutset
                    width: parent.width + Theme.focusRingOutset * 2
                    height: parent.height + Theme.focusRingOutset * 2
                    topLeftRadius: parent.topLeftRadius + Theme.focusRingOutset
                    bottomLeftRadius: parent.bottomLeftRadius + Theme.focusRingOutset
                    topRightRadius: parent.topRightRadius + Theme.focusRingOutset
                    bottomRightRadius: parent.bottomRightRadius + Theme.focusRingOutset
                    color: "transparent"
                    border.width: Theme.focusRingWidth
                    border.color: Theme.focusRing
                    visible: action.visualFocus
                }

                Behavior on topRightRadius {
                    enabled: app.motion

                    NumberAnimation {
                        id: splitLeadingShapeSpring

                        objectName: "splitLeadingShapeSpring"
                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

            }

            contentItem: Item {
                Row {
                    spacing: 8
                    anchors.verticalCenter: parent.verticalCenter
                    x: (parent.width - width) / 2 + Theme.opticalShift(control.outer, control.inner)

                    Item {
                        width: control.iconSize
                        height: control.iconSize
                        anchors.verticalCenter: parent.verticalCenter
                        visible: control.symbol.length > 0

                        Icon {
                            anchors.centerIn: parent
                            name: control.symbol
                            size: control.iconSize
                            ink: action.ink
                        }

                    }

                    KanadeText {
                        id: label

                        anchors.verticalCenter: parent.verticalCenter
                        text: control.text
                        font.pixelSize: Theme.labelLarge
                        labelRole: true
                        color: action.ink
                    }

                }

            }

        }

        AbstractButton {
            id: reveal

            objectName: "splitButtonMenu"
            width: control.chevronSpace * 2 + control.chevronSize
            height: control.unit
            hoverEnabled: true
            focusPolicy: Qt.StrongFocus
            Accessible.name: "More options for " + control.text
            onClicked: {
                menuLoader.active = true;
                if (!menuLoader.item)
                    return ;

                control.menuOpen = true;
                menuLoader.item.popup(reveal, reveal.width - menuLoader.item.width, reveal.height + 4);
            }

            background: Rectangle {
                objectName: "splitButtonMenuShape"
                color: control.filled ? Theme.primary : control.tonal ? Theme.high : Theme.clear(Theme.high)
                topLeftRadius: control.menuOpen ? control.outer : reveal.down ? control.innerPressed : control.inner
                bottomLeftRadius: topLeftRadius
                topRightRadius: control.outer
                bottomRightRadius: control.outer
                border.width: control.filled || control.tonal ? 0 : 1
                border.color: Theme.outlineVariant

                Rectangle {
                    anchors.fill: parent
                    topLeftRadius: parent.topLeftRadius
                    bottomLeftRadius: parent.bottomLeftRadius
                    topRightRadius: parent.topRightRadius
                    bottomRightRadius: parent.bottomRightRadius
                    color: control.filled ? Theme.primaryText : Theme.primary
                    opacity: reveal.down || reveal.visualFocus ? Theme.pressedOpacity : reveal.hovered ? Theme.hoverOpacity : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.springFastEffectsMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastEffects
                        }

                    }

                }

                Rectangle {
                    objectName: "splitMenuFocusRing"
                    x: -Theme.focusRingOutset
                    y: -Theme.focusRingOutset
                    width: parent.width + Theme.focusRingOutset * 2
                    height: parent.height + Theme.focusRingOutset * 2
                    topLeftRadius: parent.topLeftRadius + Theme.focusRingOutset
                    bottomLeftRadius: parent.bottomLeftRadius + Theme.focusRingOutset
                    topRightRadius: parent.topRightRadius + Theme.focusRingOutset
                    bottomRightRadius: parent.bottomRightRadius + Theme.focusRingOutset
                    color: "transparent"
                    border.width: Theme.focusRingWidth
                    border.color: Theme.focusRing
                    visible: reveal.visualFocus
                }

                Behavior on topLeftRadius {
                    enabled: app.motion

                    NumberAnimation {
                        id: splitTrailingShapeSpring

                        objectName: "splitTrailingShapeSpring"
                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

            }

            contentItem: Item {
                Icon {
                    objectName: "splitButtonChevron"
                    name: "chevron"
                    size: control.chevronSize
                    x: (parent.width - width) / 2 + Theme.opticalShift(control.inner, control.outer)
                    y: (parent.height - height) / 2
                    ink: action.ink
                    rotation: control.menuOpen ? 270 : 90

                    Behavior on rotation {
                        enabled: app.motion

                        NumberAnimation {
                            duration: Theme.springFastSpatialMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastSpatial
                        }

                    }

                }

            }

        }

    }

    Loader {
        id: menuLoader

        active: false
        onItemChanged: {
            if (item) {
                item.closed.connect(function() {
                control.menuOpen = false;
            });
            }
        }
    }

}

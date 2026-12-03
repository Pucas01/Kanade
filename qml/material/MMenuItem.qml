import QtQuick
import QtQuick.Controls

MenuItem {

    id: control

    property string symbol: ""
    property string shortcut: ""
    property bool firstInRun: false
    property bool lastInRun: false
    readonly property color disabledInk: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, Theme.disabledContentOpacity)
    readonly property color ink: !control.enabled ? disabledInk : control.checked ? Theme.secondaryContainerText : Theme.text
    readonly property color leadingInk: !control.enabled ? disabledInk : control.checked ? ink : Theme.muted
    property bool built: false
    readonly property bool showsTick: checkable && checked
    readonly property bool hasLeading: showsTick || symbol.length > 0
    readonly property real leadingSpace: 28
    readonly property real shortcutGap: 12

    onVisibleChanged: {
        if (visible) {
            built = true;
        }
    }
    Component.onCompleted: {
        if (visible) {
            built = true;
        }
    }
    arrow: null
    implicitHeight: 48
    height: visible ? implicitHeight : 0
    leftPadding: 16
    rightPadding: 16
    palette.windowText: control.ink
    Accessible.name: control.text + (control.shortcut ? ", " + control.shortcut : "")

    indicator: Icon {
        objectName: "menuItemLeading"
        name: control.showsTick ? "check" : control.symbol
        size: 20
        ink: control.leadingInk
        visible: control.hasLeading
        x: control.mirrored ? control.width - width - control.rightPadding : control.leftPadding
        y: (control.height - height) / 2 + Math.round(Theme.labelLarge * 0.115)
    }

    contentItem: Loader {
        active: control.built

        sourceComponent: Item {
            KanadeText {
                objectName: "menuItemLabel"
                anchors.verticalCenter: parent.verticalCenter
                x: control.mirrored ? 0 : control.leadingSpace
                width: parent.width - control.leadingSpace - (shortcutLabel.visible ? shortcutLabel.width + control.shortcutGap : 0)
                text: control.text
                color: control.ink
                font.pixelSize: Theme.bodyLarge
                elide: Text.ElideRight
            }

            KanadeText {
                id: shortcutLabel

                objectName: "menuItemShortcut"
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                visible: control.shortcut.length > 0
                text: control.shortcut
                color: Theme.muted
                font.pixelSize: Theme.labelSmall
                labelRole: true
                Accessible.ignored: true
            }

        }

    }

    background: Loader {
        x: 4
        width: control.width - 8
        height: control.height
        active: control.built

        sourceComponent: Item {
            Rectangle {
                objectName: "menuItemContainer"
                height: parent.height
                width: parent.width
                topLeftRadius: control.checked || control.firstInRun ? Theme.shapeMedium : Theme.shapeExtraSmall
                topRightRadius: topLeftRadius
                bottomLeftRadius: control.checked || control.lastInRun ? Theme.shapeMedium : Theme.shapeExtraSmall
                bottomRightRadius: bottomLeftRadius
                color: control.checked ? Theme.secondaryContainer : Theme.surfaceLow

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.fast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.fastEffectsCurve
                    }

                }

            }

            Rectangle {
                objectName: "menuItemStateLayer"
                anchors.fill: parent
                radius: Theme.shapeMedium
                color: control.ink
                opacity: control.down || control.visualFocus ? Theme.pressedOpacity : control.highlighted ? Theme.hoverOpacity : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.fast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.fastEffectsCurve
                    }

                }

            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: Theme.shapeSmall
                color: "transparent"
                border.color: Theme.focusRing
                border.width: Theme.focusRingWidth
                visible: control.visualFocus
            }

        }

    }

}

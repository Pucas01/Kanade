import QtQuick
import QtQuick.Controls
import "../player"

AbstractButton {
    id: control

    property string symbol: ""
    property string artUrl: ""
    property bool selected: false
    property bool expanded: false
    property bool badged: false
    property int badgeCount: -1
    property real itemPadding: 0

    implicitWidth: expanded ? 220 : 80
    implicitHeight: expanded ? 56 : 64
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.PageTab
    Accessible.name: text
    Accessible.selected: selected

    background: Item {
        Rectangle {

            id: pill

            property real progress: control.selected ? 1 : 0

            objectName: "navigationIndicator"
            x: control.expanded ? control.itemPadding : (parent.width - width) / 2
            y: control.expanded ? 0 : 4
            width: control.expanded ? parent.width - control.itemPadding : 56
            height: control.expanded ? parent.height : 32
            radius: control.down ? Theme.shapeLarge : Theme.shapeFull(height)
            color: "transparent"

            Rectangle {
                objectName: "navigationIndicatorFill"
                width: parent.width * Math.max(0, parent.progress)
                height: parent.height
                x: (parent.width - width) / 2
                radius: parent.radius
                color: Theme.secondaryContainer
                opacity: Math.min(1, Math.max(0, parent.progress))
                visible: parent.progress > 0
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.secondaryContainerText
                opacity: control.down || control.visualFocus ? Theme.pressedOpacity : control.hovered ? Theme.hoverOpacity : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.fast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.fastEffectsCurve
                    }

                }

            }

            Behavior on radius {
                enabled: app.motion

                NumberAnimation {
                    duration: Theme.springEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springEffects
                }

            }

            Behavior on progress {
                enabled: app.motion

                NumberAnimation {
                    objectName: "navigationIndicatorGrowth"
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

            }

        }

        Rectangle {
            objectName: "navigationFocusRing"
            anchors.fill: parent
            anchors.margins: 2
            radius: Theme.shapeLarge
            anchors.leftMargin: control.expanded ? control.itemPadding + 2 : 2
            color: "transparent"
            border.color: Theme.focusRing
            border.width: Theme.focusRingWidth
            visible: control.visualFocus
        }

    }

    contentItem: Item {
        Item {
            objectName: "navigationStack"
            anchors.fill: parent
            visible: opacity > 0
            opacity: control.expanded ? 0 : 1

            Icon {
                id: stackGlyph

                anchors.horizontalCenter: parent.horizontalCenter
                y: 8
                name: control.symbol
                fill: control.selected ? 1 : 0
                ink: control.selected ? Theme.secondaryContainerText : Theme.muted
                Accessible.ignored: true

                Behavior on ink {
                    ColorAnimation {
                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

            }

            MBadge {
                objectName: "navigationBadge"
                present: control.badged || control.badgeCount >= 0
                count: control.badgeCount
                subject: control.text
                x: stackGlyph.x + stackGlyph.width - inset
                y: stackGlyph.y - height + lift
            }

            SungText {
                objectName: "navigationLabel"
                y: 40
                width: parent.width
                height: 20
                text: control.text
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.labelMedium
                labelRole: true
                typeRole: "labelMedium"
                color: control.selected ? Theme.secondary : Theme.muted
                Accessible.ignored: true

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        Row {
            objectName: "navigationRow"
            anchors.fill: parent
            anchors.leftMargin: control.itemPadding + 16
            anchors.rightMargin: 16
            spacing: 8
            visible: opacity > 0
            opacity: control.expanded ? 1 : 0

            Item {
                width: 24
                height: 24
                anchors.verticalCenter: parent.verticalCenter

                Icon {
                    anchors.centerIn: parent
                    visible: !control.artUrl
                    name: control.symbol
                    fill: control.selected ? 1 : 0
                    ink: control.selected ? Theme.secondaryContainerText : Theme.muted
                    Accessible.ignored: true

                    Behavior on ink {
                        ColorAnimation {
                            duration: Theme.springEffectsMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springEffects
                        }

                    }

                }

                Artwork {
                    anchors.centerIn: parent
                    visible: !!control.artUrl
                    width: 24
                    height: 24
                    radius: Theme.shapeSmall
                    pixels: 96
                    url: control.artUrl
                }

                MBadge {
                    objectName: "navigationWideBadge"
                    present: control.badged || control.badgeCount >= 0
                    count: control.badgeCount
                    subject: control.text
                    x: parent.width - inset
                    y: -height + lift
                }

            }

            SungText {
                objectName: "navigationWideLabel"
                width: parent.width - 32
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: control.text
                elide: Text.ElideRight
                font.pixelSize: Theme.labelLarge
                labelRole: true
                typeRole: "labelLarge"
                color: control.selected ? Theme.secondaryContainerText : Theme.muted
                Accessible.ignored: true

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

    }

}

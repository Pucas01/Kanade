import QtQuick
import QtQuick.Controls
import "../player"

AbstractButton {
    id: control

    property string symbol: ""
    property string artUrl: ""
    property bool selected: false
    property bool expanded: false
    property real expansion: expanded ? 1 : 0
    readonly property real stackOpacity: 1 - Math.min(1, Math.max(0, expansion * 2))
    readonly property real rowOpacity: Math.min(1, Math.max(0, expansion * 2 - 1))
    property bool badged: false
    property int badgeCount: -1
    property real itemPadding: 0

    implicitWidth: 80 + 140 * expansion
    implicitHeight: 64 - 8 * expansion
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
            x: (parent.width - width) / 2 * (1 - control.expansion) + control.itemPadding * control.expansion
            y: 3 * (1 - control.expansion)
            width: (parent.width - 8) * (1 - control.expansion) + (parent.width - control.itemPadding) * control.expansion
            height: 58 + (parent.height - 58) * control.expansion
            radius: control.down ? Theme.shapeLarge : Theme.shapeLarge + (Theme.shapeFull(height) - Theme.shapeLarge) * Math.min(1, Math.max(0, control.expansion))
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
            opacity: control.stackOpacity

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

            KanadeText {
                objectName: "navigationLabel"
                y: 40
                width: parent.width
                height: 20
                text: control.text
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.labelMedium
                labelRole: true
                typeRole: "labelMedium"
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

        }

        Row {
            objectName: "navigationRow"
            anchors.fill: parent
            anchors.leftMargin: control.itemPadding + 16
            anchors.rightMargin: 16
            spacing: 8
            visible: opacity > 0
            opacity: control.rowOpacity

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

            KanadeText {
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

        }

    }

}


import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: bar

    property var destinations: []
    property var badgedKeys: []
    property bool hugsContent: false
    property bool edgeToEdge: false
    property string current: ""

    signal chosen(string key)

    objectName: "navigationBar"
    implicitHeight: 64
    implicitWidth: row.implicitWidth + 16
    radius: edgeToEdge ? 0 : Theme.shapeFull(height)
    color: Theme.container
    Accessible.role: Accessible.PageTabList
    Accessible.name: "Navigation"

    RowLayout {
        id: row

        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 0

        Repeater {

            model: bar.destinations

            delegate: AbstractButton {
                id: destination

                required property var modelData
                readonly property bool active: bar.current === modelData.key
                readonly property int pad: 16
                readonly property real fullIndicator: content.implicitWidth + pad * 2

                objectName: "navBar_" + modelData.key
                Layout.fillWidth: !bar.hugsContent
                Layout.preferredWidth: bar.hugsContent ? fullIndicator : -1
                Layout.preferredHeight: bar.implicitHeight
                Layout.alignment: Qt.AlignVCenter
                hoverEnabled: true
                focusPolicy: Qt.StrongFocus
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.label
                Accessible.selected: active
                onClicked: bar.chosen(modelData.key)

                Rectangle {
                    objectName: "navBarStateLayer_" + destination.modelData.key
                    width: destination.fullIndicator
                    height: 40
                    x: content.x - destination.pad
                    y: content.y + (content.height - height) / 2
                    radius: Theme.shapeFull(height)
                    color: destination.down || destination.visualFocus ? Qt.rgba(Theme.secondaryContainerText.r, Theme.secondaryContainerText.g, Theme.secondaryContainerText.b, Theme.pressedOpacity) : destination.hovered ? Qt.rgba(Theme.secondaryContainerText.r, Theme.secondaryContainerText.g, Theme.secondaryContainerText.b, Theme.hoverOpacity) : Qt.rgba(Theme.secondaryContainerText.r, Theme.secondaryContainerText.g, Theme.secondaryContainerText.b, 0)

                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.springEffectsMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springEffects
                        }

                    }

                }

                Rectangle {
                    id: indicator

                    objectName: "navBarIndicator_" + destination.modelData.key
                    width: destination.active ? destination.fullIndicator : 0
                    height: 40
                    x: content.x - destination.pad + (destination.fullIndicator - width) / 2
                    y: content.y + (content.height - height) / 2
                    radius: Theme.shapeFull(height)
                    color: Theme.secondaryContainer

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.springSpatialMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springSpatial
                        }

                    }

                }

                GridLayout {
                    id: content

                    anchors.centerIn: parent
                    flow: GridLayout.LeftToRight
                    columnSpacing: 4

                    Item {
                        id: iconSlot

                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 24
                        implicitHeight: 24

                        Icon {
                            id: glyph

                            anchors.centerIn: parent
                            name: destination.modelData.icon
                            size: 24
                            fill: destination.active ? 1 : 0
                            ink: destination.active ? Theme.secondaryContainerText : Theme.muted

                            Behavior on ink {
                                ColorAnimation {
                                    duration: Theme.springEffectsMs
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.springEffects
                                }

                            }

                        }

                        MBadge {
                            objectName: "navBarBadge_" + destination.modelData.key
                            present: bar.badgedKeys.indexOf(destination.modelData.key) >= 0
                            count: -1
                            subject: destination.modelData.label
                            x: glyph.x + glyph.width - inset
                            y: glyph.y - height + lift
                        }

                    }

                    KanadeText {
                        objectName: "navBarLabel_" + destination.modelData.key
                        Layout.alignment: Qt.AlignHCenter
                        text: destination.modelData.label
                        font.pixelSize: Theme.labelMedium
                        labelRole: true
                        typeRole: "labelMedium"
                        color: destination.active ? Theme.secondaryContainerText : Theme.muted

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.springEffectsMs
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.springEffects
                            }

                        }

                    }

                }

                Rectangle {
                    objectName: "navBarFocusRing_" + destination.modelData.key
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: Theme.shapeFull(height)
                    color: "transparent"
                    border.width: Theme.focusRingWidth
                    border.color: Theme.focusRing
                    visible: destination.visualFocus
                }

            }

        }

    }

}


import QtQuick
import QtQuick.Controls

Item {
    id: root

    property var actions: []
    property string symbol: "plus"
    property string label: ""
    property bool open: false
    readonly property int count: actions.length
    property real staggerCount: open ? count : 0
    readonly property int visibleCount: staggerCount >= count - 1 ? count : Math.max(0, Math.floor(staggerCount + 0.001))
    readonly property real fabSize: 56
    readonly property real closeSize: 56
    property bool downward: false
    property bool leadingEdge: false
    property bool extended: false

    function close() {
        open = false;
    }

    objectName: "fabMenu"
    implicitWidth: fab.width
    implicitHeight: fab.height
    z: 40
    onOpenChanged: open ? menu.open() : menu.close()

    Popup {
        id: menu

        objectName: "fabMenuPopup"
        parent: fab
        padding: 0
        background: null
        modal: true
        dim: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        onClosed: root.open = false
        x: root.leadingEdge ? 0 : fab.width - width
        y: root.downward ? fab.height + 8 : -height - 8
        margins: 12

        enter: Transition {
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.springFastEffectsMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

        }

        exit: Transition {
            NumberAnimation {
                property: "opacity"
                from: 1
                to: 0
                duration: Theme.springFastEffectsMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

        }

        contentItem: Column {
            id: items

            objectName: "fabMenuItems"
            spacing: 4

            Repeater {
                model: root.open ? root.actions : []

                delegate: AbstractButton {
                    id: entry

                    required property var modelData
                    required property int index
                    readonly property bool revealed: root.downward ? index < root.visibleCount : index >= root.count - root.visibleCount

                    objectName: "fabMenuItem_" + index
                    visible: revealed
                    width: revealed ? implicitWidth : 0
                    opacity: revealed ? 1 : 0
                    x: root.leadingEdge ? 0 : parent.width - width
                    height: 56
                    leftPadding: 24
                    rightPadding: 24
                    implicitWidth: leftPadding + contentItem.implicitWidth + rightPadding
                    hoverEnabled: true
                    focusPolicy: Qt.StrongFocus
                    Accessible.name: modelData.label
                    onClicked: {
                        root.close();
                        if (modelData.action)
                            modelData.action();

                    }

                    MFocusRing {
                        objectName: "fabMenuItemFocusRing"
                        target: entry.background
                        targetRadius: Theme.shapeFull(Math.min(entry.background.width, entry.background.height))
                        visible: entry.visualFocus
                    }

                    Behavior on width {
                        enabled: app.motion

                        NumberAnimation {
                            duration: Theme.springFastSpatialMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastSpatial
                        }

                    }

                    Behavior on opacity {
                        enabled: app.motion

                        NumberAnimation {
                            duration: Theme.springFastEffectsMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastEffects
                        }

                    }

                    background: Rectangle {
                        radius: Theme.shapeFull(entry.height)
                        color: Theme.primaryContainer

                        MElevation {
                            anchors.fill: parent
                            radius: parent.radius
                            level: 3
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            color: Theme.containerText
                            opacity: entry.down || entry.visualFocus ? Theme.pressedOpacity : entry.hovered ? Theme.hoverOpacity : 0

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: Theme.springFastEffectsMs
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.fastEffectsCurve
                                }

                            }

                        }

                    }

                    contentItem: Row {
                        spacing: 8

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: entry.modelData.symbol || ""
                            size: 24
                            ink: Theme.containerText
                        }

                        KanadeText {
                            id: entryLabel

                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.label
                            color: Theme.containerText
                            font.pixelSize: Theme.titleMedium
                            typeRole: "titleMedium"
                        }

                    }

                }

            }

        }

    }

    AbstractButton {
        id: fab

        objectName: "fab"
        width: root.open ? root.closeSize : root.extended ? Theme.extendedFabInset * 2 + 24 + Theme.extendedFabGap + fabLabel.implicitWidth : root.fabSize
        height: root.open ? root.closeSize : root.extended ? Theme.extendedFabHeight : root.fabSize
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.name: root.open ? "Close actions" : (root.label || "Actions")
        onClicked: root.open = !root.open

        MFocusRing {
            objectName: "fabFocusRing"
            target: fab.background
            targetRadius: fab.background.radius
            visible: fab.visualFocus
        }

        Behavior on width {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

        Behavior on height {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

        background: Rectangle {
            objectName: "fabShape"
            color: root.open ? Theme.primary : Theme.primaryContainer
            radius: root.open ? Theme.shapeFull(fab.height) : Theme.shapeLarge

            MElevation {
                anchors.fill: parent
                radius: parent.radius
                level: fab.hovered && !fab.down ? 4 : 3
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: root.open ? Theme.primaryText : Theme.containerText
                opacity: fab.down || fab.visualFocus ? Theme.pressedOpacity : fab.hovered ? Theme.hoverOpacity : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.springFastEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.fastEffectsCurve
                    }

                }

            }

            Behavior on radius {
                enabled: app.motion

                NumberAnimation {
                    duration: Theme.springFastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastSpatial
                }

            }

            Behavior on color {
                ColorAnimation {
                    duration: Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastEffects
                }

            }

        }

        contentItem: Item {
            KanadeText {
                id: fabLabel

                objectName: "fabLabel"
                visible: root.extended && !root.open
                text: root.label
                font.pixelSize: Theme.titleMedium
                typeRole: "titleMedium"
                color: Theme.containerText
                anchors.verticalCenter: parent.verticalCenter
                x: Theme.extendedFabInset + 24 + Theme.extendedFabGap
            }

            Icon {
                objectName: "fabIcon"
                anchors.verticalCenter: parent.verticalCenter
                x: fabLabel.visible ? Theme.extendedFabInset : (parent.width - width) / 2
                name: root.open ? "close" : root.symbol
                size: root.open ? 20 : 24
                ink: root.open ? Theme.primaryText : Theme.containerText
                rotation: root.open ? 90 : 0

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

    Behavior on staggerCount {
        enabled: app.motion

        NumberAnimation {
            duration: Theme.springSlowEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSlowEffects
        }

    }

}

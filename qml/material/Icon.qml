import QtQuick

Item {
    id: icon

    property string name: "play"
    property color ink: Theme.text
    property real size: 24
    property real fill: 1
    property real besideText: 0
    readonly property bool hasOutline: ["home", "library", "heart", "pin"].indexOf(name) >= 0
    readonly property bool hasSemibold: ["shuffle", "repeat", "repeat_one"].indexOf(name) >= 0
    readonly property bool layered: hasOutline || hasSemibold
    readonly property string restSymbol: hasOutline ? name + "_outline" : name
    readonly property string selectedSymbol: hasSemibold ? name + "_semibold" : name
    readonly property bool live: icon.name.length > 0 && icon.visible && (!icon.Window.window || icon.Window.window.visible)

    objectName: "materialIcon"
    anchors.verticalCenterOffset: besideText > 0 ? Math.round(besideText * 0.115) : 0
    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    Loader {
        anchors.fill: parent
        active: icon.layered

        sourceComponent: Image {
            objectName: "iconOutline"
            anchors.fill: parent
            visible: icon.fill < 1
            source: icon.live ? "image://symbols/" + icon.restSymbol + "/" + Math.round(icon.size) + "/" + icon.ink.toString().substring(1) : ""
            sourceSize: Qt.size(icon.size * Screen.devicePixelRatio, icon.size * Screen.devicePixelRatio)
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

    }

    Image {
        objectName: "iconFill"
        anchors.fill: parent
        opacity: icon.layered ? icon.fill : 1
        source: icon.live ? "image://symbols/" + icon.selectedSymbol + "/" + Math.round(icon.size) + "/" + icon.ink.toString().substring(1) : ""
        sourceSize: Qt.size(icon.size * Screen.devicePixelRatio, icon.size * Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        smooth: true

        Behavior on opacity {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springEffectsMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springEffects
            }

        }

    }

}

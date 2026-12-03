import QtQuick
import QtQuick.Layouts
import "../material"

Rectangle {
    id: hud

    property string symbol: "volume"
    property string label: ""
    property bool shown: false

    function show(icon, text) {
        symbol = icon;
        label = text;
        shown = true;
        dismiss.restart();
    }

    objectName: "playbackHud"
    visible: opacity > 0
    opacity: shown ? 1 : 0
    width: Math.max(120, contents.implicitWidth + 32)
    height: 48
    radius: Theme.shapeFull(48)
    color: Theme.high
    Accessible.role: Accessible.StaticText
    Accessible.name: label

    Timer {
        id: dismiss

        interval: 1100
        onTriggered: hud.shown = false
    }

    RowLayout {
        id: contents

        anchors.centerIn: parent
        spacing: 12

        Icon {
            name: hud.symbol
            size: 24
            ink: Theme.primary
        }

        KanadeText {
            text: hud.label
            color: Theme.text
            font.pixelSize: Theme.titleMedium
            typeRole: "titleMedium"
            font.features: {
                "tnum": 1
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

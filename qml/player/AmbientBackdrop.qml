import QtQuick
import Kanade.Native 1.0
import "../material"

Item {
    id: backdrop

    property string url: ""
    property color scrim: Theme.background
    property real dim: 0.8
    property bool allowed: true
    property string heldUrl: ""
    property real corner: 0
    property real drift: 1
    readonly property bool active: allowed && app.ambientBackdrop && !!url
    readonly property real effectiveDim: art.ready ? art.minimumScrim(scrim, Theme.muted, dim, Theme.textContrast) : dim
    readonly property bool drifts: corner <= 0
    readonly property bool animating: drifts && active && visible && app.motion && Window.window && Window.window.visible && Window.window.visibility !== Window.Minimized
    readonly property bool reactive: animating && app.backdropPulse && app.playing
    readonly property real level: reactive ? Math.max(app.audioLevels[0] || 0, app.audioLevels[1] || 0) : 0
    property real pulse: level

    objectName: "ambientBackdrop"
    onUrlChanged: {
        if (url) {
            heldUrl = url;
        }
    }
    onActiveChanged: {
        if (active) {
            heldUrl = url;
        }
    }
    visible: active || opacity > 0
    opacity: active ? 1 : 0
    clip: true
    onAnimatingChanged: {
        if (!animating) {
            backdrop.drift = 1;
            sway.x = 0;
            sway.y = 0;
        }
    }

    RoundedArt {
        id: art

        objectName: "ambientArt"
        anchors.fill: parent
        radius: backdrop.corner
        pixels: 160
        blur: 22
        crossfade: backdrop.visible && app.motion && Window.window && Window.window.visible && Window.window.visibility !== Window.Minimized
        source: backdrop.visible && backdrop.opacity > 0 ? (backdrop.active ? backdrop.url : backdrop.heldUrl) : ""
        transformOrigin: Item.Center
        scale: backdrop.drifts ? 1.08 * backdrop.drift * (1 + 0.035 * backdrop.pulse) : 1

        transform: Translate {
            id: sway
        }

    }

    SequentialAnimation {
        running: backdrop.animating
        loops: Animation.Infinite

        NumberAnimation {
            target: backdrop
            property: "drift"
            to: 1.06
            duration: 14000
            easing.type: Easing.InOutSine
        }

        NumberAnimation {
            target: backdrop
            property: "drift"
            to: 1
            duration: 14000
            easing.type: Easing.InOutSine
        }

    }

    SequentialAnimation {
        running: backdrop.animating
        loops: Animation.Infinite

        ParallelAnimation {
            NumberAnimation {
                target: sway
                property: "x"
                to: 24
                duration: 19000
                easing.type: Easing.InOutSine
            }

            NumberAnimation {
                target: sway
                property: "y"
                to: -16
                duration: 19000
                easing.type: Easing.InOutSine
            }

        }

        ParallelAnimation {
            NumberAnimation {
                target: sway
                property: "x"
                to: -24
                duration: 19000
                easing.type: Easing.InOutSine
            }

            NumberAnimation {
                target: sway
                property: "y"
                to: 16
                duration: 19000
                easing.type: Easing.InOutSine
            }

        }

    }

    Rectangle {
        objectName: "ambientScrim"
        anchors.fill: parent
        radius: backdrop.corner
        color: Qt.rgba(backdrop.scrim.r, backdrop.scrim.g, backdrop.scrim.b, backdrop.effectiveDim)
    }

    Rectangle {
        anchors.fill: parent
        radius: backdrop.corner

        gradient: Gradient {
            GradientStop {
                position: 0
                color: "transparent"
            }

            GradientStop {
                position: 0.55
                color: "transparent"
            }

            GradientStop {
                position: 1
                color: Qt.rgba(backdrop.scrim.r, backdrop.scrim.g, backdrop.scrim.b, 0.6)
            }

        }

    }

    Behavior on pulse {
        enabled: app.motion

        NumberAnimation {
            duration: Theme.springSlowEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSlowEffects
        }

    }

    Behavior on opacity {
        enabled: app.motion

        NumberAnimation {
            duration: Theme.springSlowEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSlowEffects
        }

    }

}

import QtQuick
import Kanade.Native 1.0
import "../material"

Item {
    id: scene

    property bool shown: false
    property bool controlsShown: true
    property bool textShown: false
    property real textTop: 0
    property real textHeight: 0
    property real topBand: 0
    property real bottomBand: 0
    property real topScrim: picture.topScrim
    property real bottomScrim: picture.bottomScrim

    function veil(strength, share) {
        return Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, strength * share);
    }

    objectName: "motionScene"
    visible: opacity > 0
    opacity: shown ? 1 : 0

    RoundedArt {
        id: still

        objectName: "motionStill"
        visible: false
        radius: 0
        pixels: 1600
        source: scene.visible ? (app.current.art || "") : ""
    }

    MotionBackdrop {
        id: picture

        objectName: "motionBackdrop"
        anchors.fill: parent
        still: still
        animation: scene.visible && app.currentMotionArt && app.currentMotionArt === motionArtwork.source.toString() ? motionArtwork : null
        surface: Theme.background
        ink: Theme.muted
        contrast: Theme.textContrast
        topBand: scene.topBand
        bottomBand: scene.bottomBand
        onSceneChanged: {
            if (mix >= 1)
                return ;

            if (app.motion && scene.visible)
                crossfade.restart();
            else
                mix = 1;
        }
    }

    NumberAnimation {
        id: crossfade

        objectName: "motionCrossfade"
        target: picture
        property: "mix"
        from: 0
        to: 1
        duration: Theme.springEffectsMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.springEffects
    }

    Item {
        anchors.fill: parent

        Rectangle {
            objectName: "motionTopScrim"
            width: parent.width
            height: scene.topBand * 2
            visible: scene.topBand > 0 && opacity > 0
            opacity: scene.controlsShown ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.normal
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.effectsCurve
                }

            }

            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: scene.veil(scene.topScrim, 1)
                }

                GradientStop {
                    position: 1 / 2
                    color: scene.veil(scene.topScrim, 1)
                }

                GradientStop {
                    position: 1 / 2 + 1 / 8
                    color: scene.veil(scene.topScrim, 0.84375)
                }

                GradientStop {
                    position: 1 / 2 + 2 / 8
                    color: scene.veil(scene.topScrim, 0.5)
                }

                GradientStop {
                    position: 1 / 2 + 3 / 8
                    color: scene.veil(scene.topScrim, 0.15625)
                }

                GradientStop {
                    position: 1
                    color: scene.veil(scene.topScrim, 0)
                }

            }

        }

        Rectangle {
            objectName: "motionBottomScrim"
            width: parent.width
            height: scene.bottomBand * 1.5
            y: parent.height - height
            visible: scene.bottomBand > 0 && opacity > 0
            opacity: scene.controlsShown ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.normal
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.effectsCurve
                }

            }

            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: scene.veil(scene.bottomScrim, 0)
                }

                GradientStop {
                    position: 1 / 12
                    color: scene.veil(scene.bottomScrim, 0.15625)
                }

                GradientStop {
                    position: 2 / 12
                    color: scene.veil(scene.bottomScrim, 0.5)
                }

                GradientStop {
                    position: 3 / 12
                    color: scene.veil(scene.bottomScrim, 0.84375)
                }

                GradientStop {
                    position: 1 / 3
                    color: scene.veil(scene.bottomScrim, 1)
                }

                GradientStop {
                    position: 1
                    color: scene.veil(scene.bottomScrim, 1)
                }

            }

        }

        Rectangle {
            readonly property real ramp: scene.textHeight / 2

            objectName: "motionLyricScrim"
            width: parent.width
            height: scene.textHeight + 2 * ramp
            y: scene.textTop - ramp
            visible: scene.textHeight > 0 && opacity > 0
            opacity: scene.textShown && !scene.controlsShown ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.normal
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.effectsCurve
                }

            }

            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: scene.veil(scene.bottomScrim, 0)
                }

                GradientStop {
                    position: 1 / 16
                    color: scene.veil(scene.bottomScrim, 0.15625)
                }

                GradientStop {
                    position: 2 / 16
                    color: scene.veil(scene.bottomScrim, 0.5)
                }

                GradientStop {
                    position: 3 / 16
                    color: scene.veil(scene.bottomScrim, 0.84375)
                }

                GradientStop {
                    position: 1 / 4
                    color: scene.veil(scene.bottomScrim, 1)
                }

                GradientStop {
                    position: 3 / 4
                    color: scene.veil(scene.bottomScrim, 1)
                }

                GradientStop {
                    position: 13 / 16
                    color: scene.veil(scene.bottomScrim, 0.84375)
                }

                GradientStop {
                    position: 14 / 16
                    color: scene.veil(scene.bottomScrim, 0.5)
                }

                GradientStop {
                    position: 15 / 16
                    color: scene.veil(scene.bottomScrim, 0.15625)
                }

                GradientStop {
                    position: 1
                    color: scene.veil(scene.bottomScrim, 0)
                }

            }

        }

    }

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.springSlowEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSlowEffects
        }

    }

    Behavior on topScrim {
        NumberAnimation {
            duration: Theme.springEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springEffects
        }

    }

    Behavior on bottomScrim {
        NumberAnimation {
            duration: Theme.springEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springEffects
        }

    }

}

import QtQuick
import QtQuick.Shapes
import "../material"

Item {
    id: glyph

    property real size: 24
    property bool paused: false
    property color ink: Theme.text
    property real progress: 0
    property bool ready: false
    readonly property bool animate: ready && app.motion && visible && Window.window && Window.window.visible && Window.window.visibility !== Window.Minimized

    function outline(right) {
        const a = right ? [[11, 8], [18, 12], [18, 12], [11, 16]] : [[8, 6], [11, 8], [11, 16], [8, 18]];
        const b = right ? [[14, 5], [18, 5], [18, 19], [14, 19]] : [[6, 5], [10, 5], [10, 19], [6, 19]];
        const points = a.map((p, i) => {
            return [p[0] + (b[i][0] - p[0]) * progress, p[1] + (b[i][1] - p[1]) * progress];
        });
        return "M" + points.map((p) => {
            return p.join(",");
        }).join(" L") + " Z";
    }

    objectName: "playbackGlyph"
    width: size
    height: size
    onPausedChanged: progress = paused ? 1 : 0
    onAnimateChanged: {
        if (!animate) {
            morph.stop();
            settle.restart();
        }
    }
    Component.onCompleted: {
        progress = paused ? 1 : 0;
        ready = true;
    }

    Timer {
        id: settle

        interval: 0
        onTriggered: {
            if (!glyph.animate) {
                morph.stop();
                glyph.progress = glyph.paused ? 1 : 0;
            }
        }
    }

    Icon {
        anchors.centerIn: parent
        size: glyph.size
        name: glyph.paused ? "pause" : "play"
        ink: glyph.ink
        visible: !morph.running
    }

    Shape {
        width: 24
        height: 24
        scale: glyph.size / 24
        transformOrigin: Item.TopLeft
        visible: morph.running

        ShapePath {
            strokeWidth: 0
            fillColor: glyph.ink

            PathSvg {
                path: glyph.outline(false)
            }

        }

        ShapePath {
            strokeWidth: 0
            fillColor: glyph.ink

            PathSvg {
                path: glyph.outline(true)
            }

        }

    }

    Behavior on progress {
        enabled: glyph.animate

        NumberAnimation {
            id: morph

            objectName: "playbackGlyphMorph"
            duration: Theme.springEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springEffects
        }

    }

}

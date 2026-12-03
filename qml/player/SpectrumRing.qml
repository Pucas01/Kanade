
import QtQuick
import QtQuick.Shapes
import "../material"

Item {
    id: ring

    property string shape: "cookie12Sided"
    property string toShape: ""
    property real morph: 0
    property real coverSize: 0
    property bool running: false
    readonly property bool listening: running && visible && app.motion && !!Window.window && Window.window.visible && Window.window.visibility !== Window.Minimized
    readonly property int barCount: 72
    readonly property real barWidth: 4
    readonly property real gap: Theme.space
    readonly property real reach: Math.max(0, (Math.min(width, height) - coverSize) / 2 - gap - barWidth)
    readonly property var starts: coverSize > 0 ? app.shapeOffset(shape, toShape, morph, (gap + barWidth / 2) / (coverSize / 2), barCount) : []
    readonly property var physics: Theme.springs.fastSpatial
    property var heights: []
    property var speeds: []
    property var segments: []
    property bool settling: false

    function bandFor(index) {
        const bands = app.audioSpectrum.length;
        const turn = ((index / barCount - 0.75) % 1 + 1) % 1;
        const fromTop = Math.min(turn, 1 - turn) * 2;
        return Math.min(bands - 1, Math.floor(fromTop * bands));
    }

    function rebuild() {
        const cx = width / 2, cy = height / 2, inner = coverSize / 2;
        const lines = [];
        for (let i = 0; i < barCount; ++i) {
            const angle = i * 2 * Math.PI / barCount;
            const start = inner * (starts[i] || 1);
            const length = Math.max(0.5, Math.min(1.15, heights[i] || 0) * reach);
            const c = Math.cos(angle), s = Math.sin(angle);
            lines.push([Qt.point(cx + start * c, cy + start * s), Qt.point(cx + (start + length) * c, cy + (start + length) * s)]);
        }
        segments = lines;
    }

    function step(seconds) {
        const dt = Math.min(0.05, seconds);
        const k = physics.stiffness, c = 2 * physics.damping * Math.sqrt(k);
        const spectrum = app.audioSpectrum;
        let moving = false;
        for (let i = 0; i < barCount; ++i) {
            const target = listening ? (spectrum[bandFor(i)] || 0) : 0;
            let x = heights[i] || 0, v = speeds[i] || 0;
            for (let n = 0; n < 4; ++n) {
                const a = -k * (x - target) - c * v;
                v += a * dt / 4;
                x += v * dt / 4;
            }
            heights[i] = x;
            speeds[i] = v;
            if (Math.abs(x - target) > 0.002 || Math.abs(v) > 0.02)
                moving = true;

        }
        settling = moving;
        rebuild();
    }

    objectName: "spectrumRing"
    Accessible.ignored: true
    onListeningChanged: {
        app.spectrumActive = listening;
        settling = true;
    }
    Component.onCompleted: app.spectrumActive = listening
    Component.onDestruction: app.spectrumActive = false
    onWidthChanged: rebuild()
    onHeightChanged: rebuild()
    onStartsChanged: rebuild()

    Connections {
        function onSettingsChanged() {
            if (!app.motion) {
                ring.heights = [];
                ring.speeds = [];
                ring.rebuild();
            }
        }

        target: app
    }

    FrameAnimation {
        objectName: "spectrumRingFrames"
        running: (ring.listening || ring.settling) && app.motion
        onTriggered: ring.step(frameTime)
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.primary
            strokeWidth: ring.barWidth
            capStyle: ShapePath.RoundCap

            PathMultiline {
                paths: ring.segments
            }

        }

    }

}


import QtQuick
import QtQuick.Shapes

Item {
    id: indicator

    property bool running: false
    property color ink: Theme.primary
    property color trackColor: "transparent"
    property string label: "Loading"
    property real progress: -1
    readonly property bool determinate: progress >= 0
    readonly property bool animating: running && !determinate && visible && app.motion && Window.window !== null && Window.window.visible && Window.window.visibility !== Window.Minimized
    readonly property var sequence: ["softBurst", "cookie9Sided", "pentagon", "pill", "sunny", "cookie4Sided", "oval"]
    readonly property int shapeCount: sequence.length
    readonly property int sampleCount: 96
    property int morphIndex: 0
    property real morphProgress: 0
    property real turn: 0
    property real spin: 0
    readonly property var fromRadii: app.shapeOutline(determinate ? "circle" : sequence[morphIndex], sampleCount)
    readonly property var toRadii: app.shapeOutline(determinate ? sequence[0] : sequence[(morphIndex + 1) % shapeCount], sampleCount)

    implicitWidth: 48
    implicitHeight: 48
    visible: running
    Accessible.role: Accessible.Indicator
    Accessible.name: label
    Accessible.ignored: !visible

    Rectangle {
        anchors.fill: parent
        radius: Theme.shapeFull(Math.min(width, height))
        color: indicator.trackColor
    }

    Shape {
        id: outline

        objectName: "loadingShape"
        anchors.centerIn: parent
        width: Math.min(indicator.width, indicator.height) * 38 / 48
        height: width
        preferredRendererType: Shape.CurveRenderer
        rotation: indicator.determinate ? 0 : indicator.morphProgress * 90 + indicator.turn + indicator.spin

        ShapePath {
            fillColor: indicator.ink
            strokeColor: "transparent"

            PathPolyline {
                path: {
                    const from = indicator.fromRadii, to = indicator.toRadii;
                    const held = indicator.determinate ? Math.min(1, indicator.progress) : indicator.morphProgress;
                    const extent = outline.width / 2;
                    const points = [];
                    for (let i = 0; i < from.length; ++i) {
                        const angle = i * 2 * Math.PI / (from.length - 1);
                        const radius = (from[i] * (1 - held) + to[i] * held) * extent;
                        points.push(Qt.point(extent + radius * Math.cos(angle), extent + radius * Math.sin(angle)));
                    }
                    return points;
                }
            }

        }

    }

    NumberAnimation {
        target: indicator
        property: "spin"
        from: 0
        to: 360
        duration: 4666
        loops: Animation.Infinite
        running: indicator.animating
    }

    SequentialAnimation {
        running: indicator.animating
        loops: Animation.Infinite

        NumberAnimation {
            objectName: "loadingMorphAnimation"
            target: indicator
            property: "morphProgress"
            from: 0
            to: 1
            duration: Theme.loadingMorphSpringMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.loadingMorphSpring
        }

        PauseAnimation {
            objectName: "loadingMorphPause"
            duration: Math.max(0, 650 - Theme.loadingMorphSpringMs)
        }

        ScriptAction {
            script: {
                indicator.turn = (indicator.turn + 90) % 360;
                indicator.morphIndex = (indicator.morphIndex + 1) % indicator.shapeCount;
                indicator.morphProgress = 0;
            }
        }

    }

}

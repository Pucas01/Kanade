
import QtQuick
import QtQuick.Shapes

Shape {
    id: outline

    property string shape: "circle"
    property string toShape: ""
    property real progress: 0
    property real pulse: 0
    property color color: Theme.high
    property color strokeColor: "transparent"
    property real strokeWidth: 0
    readonly property int sampleCount: Math.max(96, Math.min(512, Math.ceil(Math.min(width, height))))
    readonly property var fromRadii: app.shapeOutline(shape, sampleCount)
    readonly property var toRadii: toShape.length ? app.shapeOutline(toShape, sampleCount) : fromRadii

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: outline.color
        strokeColor: outline.strokeColor
        strokeWidth: outline.strokeWidth

        PathPolyline {
            path: {
                const from = outline.fromRadii, to = outline.toRadii;
                const t = outline.progress, deepen = 1 + outline.pulse;
                const extent = Math.min(outline.width, outline.height) / 2 - outline.strokeWidth / 2;
                const cx = outline.width / 2, cy = outline.height / 2;
                const points = [];
                for (let i = 0; i < from.length; ++i) {
                    const angle = i * 2 * Math.PI / (from.length - 1);
                    const radius = 1 - (1 - (from[i] + (to[i] - from[i]) * t)) * deepen;
                    points.push(Qt.point(cx + radius * extent * Math.cos(angle), cy + radius * extent * Math.sin(angle)));
                }
                return points;
            }
        }

    }

}

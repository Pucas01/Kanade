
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
    readonly property int sampleCount: Math.max(64, Math.min(256, Math.ceil(Math.min(width, height) * 0.75)))
    readonly property var fromRadii: app.shapeOutline(shape, sampleCount)
    readonly property var toRadii: toShape.length ? app.shapeOutline(toShape, sampleCount) : fromRadii

    readonly property var unitCircle: {
        const count = fromRadii.length, cos = new Array(count), sin = new Array(count);
        for (let i = 0; i < count; ++i) {
            const angle = i * 2 * Math.PI / (count - 1);
            cos[i] = Math.cos(angle);
            sin[i] = Math.sin(angle);
        }
        return {cos, sin};
    }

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
                const cos = outline.unitCircle.cos, sin = outline.unitCircle.sin;
                const points = new Array(from.length);
                for (let i = 0; i < from.length; ++i) {
                    const radius = (1 - (1 - (from[i] + (to[i] - from[i]) * t)) * deepen) * extent;
                    points[i] = Qt.point(cx + radius * cos[i], cy + radius * sin[i]);
                }
                return points;
            }
        }

    }

}

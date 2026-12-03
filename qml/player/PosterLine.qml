
import QtQuick
import "../material"

Item {
    id: poster

    property string text: ""
    property real pixelSize: 25
    property real rowHeight: 31
    property real restHeight: 31
    property real letterSpacing: 0
    property color restColor: Theme.primary
    property bool shown: false
    property real progress: 0
    readonly property var styles: [{
        "weight": 850,
        "width": 120,
        "round": 100,
        "slant": 0,
        "accent": true
    }, {
        "weight": 300,
        "width": 70,
        "round": 0,
        "slant": 0,
        "accent": false
    }, {
        "weight": 650,
        "width": 95,
        "round": 0,
        "slant": -10,
        "accent": true
    }, {
        "weight": 450,
        "width": 55,
        "round": 100,
        "slant": 0,
        "accent": false
    }]
    readonly property int restWeight: Font.Medium
    readonly property real restWidth: Theme.regularWidth
    readonly property real largest: 1.5
    readonly property var levels: [25, 50, 75, 100, 125, 151]
    property var rows: []
    property real spaceWidth: 0
    property var measureWord: null

    signal restored()

    function snapped(value, step, low, high) {
        return Math.max(low, Math.min(high, Math.round(value / step) * step));
    }

    function nearestLevel(width) {
        let best = 0;
        for (let i = 1; i < levels.length; ++i) if (Math.abs(levels[i] - width) < Math.abs(levels[best] - width)) {
            best = i;
        }
        return best;
    }

    function stepped(t) {
        return Math.max(0, Math.min(1, Math.round(t * 2) / 2));
    }

    function axesAt(style, level, step) {
        if (step <= 0)
            return {
            "weight": restWeight,
            "width": restWidth,
            "round": 0,
            "slant": 0
        };

        if (step >= 1)
            return {
            "weight": style.weight,
            "width": levels[level],
            "round": style.round,
            "slant": style.slant
        };

        return {
            "weight": snapped((restWeight + style.weight) / 2, 50, 1, 1000),
            "width": levels[nearestLevel((restWidth + levels[level]) / 2)],
            "round": snapped(style.round / 2, 25, 0, 100),
            "slant": snapped(style.slant / 2, 2.5, -10, 0)
        };
    }

    function measure(word, weight, width, round, slant) {
        return measureWord(word, pixelSize, letterSpacing, weight, width, round, slant);
    }

    function layoutRows() {
        const words = text.split(/\s+/).filter((w) => {
            return w.length;
        });
        const measureWidth = width;
        if (!words.length || measureWidth <= 0) {
            rows = [];
            return ;
        }
        const space = measure(" ", restWeight, restWidth, 0, 0);
        spaceWidth = space;
        const plain = words.map((w) => {
            return measure(w, restWeight, restWidth, 0, 0);
        });
        const broken = [];
        let row = [], used = 0;
        for (let i = 0; i < words.length; ++i) {
            const extra = row.length ? space + plain[i] : plain[i];
            if (row.length && used + extra > measureWidth + 0.01) {
                broken.push(row);
                row = [];
                used = 0;
            }
            used += row.length ? space + plain[i] : plain[i];
            row.push(i);
        }
        if (row.length)
            broken.push(row);

        let seed = 0;
        for (let i = 0; i < text.length; ++i) seed = (seed * 31 + text.charCodeAt(i)) % 997
        const laid = [];
        for (const indices of broken) {
            const entries = indices.map((i) => {
                return ({
                    "text": words[i],
                    "plain": plain[i],
                    "style": styles[(i + seed) % styles.length]
                });
            });
            const at = (e, level, size) => {
                return measure(e.text, e.style.weight, levels[level], e.style.round, e.style.slant) * size / pixelSize;
            };
            const total = (size) => {
                return entries.reduce((sum, e) => {
                    return sum + at(e, e.level, size);
                }, space * (entries.length - 1) * size / pixelSize);
            };
            const fit = (size) => {
                for (const e of entries) e.level = nearestLevel(e.style.width)
                while (total(size) > measureWidth) {
                    const e = entries.filter((e) => {
                        return e.level > 0;
                    }).sort((x, y) => {
                        return at(y, y.level, size) - at(x, x.level, size);
                    })[0];
                    if (!e)
                        break;

                    --e.level;
                }
                for (; ; ) {
                    const room = measureWidth - total(size);
                    let best = null, gain = 0;
                    for (const e of entries) {
                        if (e.level >= levels.length - 1)
                            continue;

                        const more = at(e, e.level + 1, size) - at(e, e.level, size);
                        if (more <= room && more > gain) {
                            best = e;
                            gain = more;
                        }
                    }
                    if (!best)
                        break;

                    ++best.level;
                }
                return total(size);
            };
            let size = pixelSize;
            let reached = fit(size);
            if (entries.every((e) => {
                return e.level === levels.length - 1;
            }) && reached < measureWidth - 0.5) {
                size = Math.max(pixelSize, Math.min(Math.floor(pixelSize * largest), Math.floor(pixelSize * measureWidth / reached)));
                reached = fit(size);
            }
            for (const e of entries) e.final = at(e, e.level, size)
            const room = measureWidth - reached;
            const gap = space * size / pixelSize;
            const fills = entries.length > 1 ? room <= gap * 0.5 * (entries.length - 1) : room <= measureWidth * 0.015;
            laid.push({
                "words": entries,
                "size": size,
                "height": Math.round(size * rowHeight / pixelSize),
                "gap": gap,
                "fills": fills
            });
        }
        rows = laid;
    }

    objectName: "posterLine"
    Accessible.ignored: true
    onProgressChanged: {
        if (!shown && progress <= 0.001) {
            restored();
        }
    }
    onShownChanged: {
        if (!shown && progress <= 0.001) {
            restored();
        }
    }
    Component.onCompleted: {
        layoutRows();
        progress = Qt.binding(() => {
            return shown ? 1 : 0;
        });
    }
    implicitHeight: rows.reduce((sum, row) => {
        return sum + (row.height - rowHeight) * progress;
    }, restHeight)
    onWidthChanged: {
        if (shown || progress > 0) {
            layoutRows();
        }
    }
    onTextChanged: layoutRows()
    onPixelSizeChanged: layoutRows()

    Column {
        Repeater {
            model: poster.rows

            Row {
                id: posterRow

                required property var modelData
                readonly property real t: poster.progress
                readonly property bool fills: modelData.fills
                readonly property real words: {
                    let total = 0;
                    for (let i = 0; i < children.length; ++i) if (children[i].objectName === "posterSlot") {
                        total += children[i].width;
                    }
                    return total;
                }
                readonly property int gaps: modelData.words.length - 1
                readonly property real justified: gaps > 0 && fills ? (poster.width - words) / gaps : modelData.gap

                objectName: "posterRow"
                height: poster.rowHeight + (modelData.height - poster.rowHeight) * t
                spacing: poster.spaceWidth + (justified - poster.spaceWidth) * Math.max(0, Math.min(1, t))

                Repeater {
                    model: posterRow.modelData.words

                    Item {
                        id: slot

                        required property var modelData
                        readonly property real t: poster.progress
                        readonly property real step: poster.stepped(t)
                        readonly property var axes: poster.axesAt(modelData.style, modelData.level, step)
                        readonly property real sizeAt: poster.pixelSize + (posterRow.modelData.size - poster.pixelSize) * t
                        readonly property real sizeDrawn: Math.round(poster.pixelSize + (posterRow.modelData.size - poster.pixelSize) * step)
                        readonly property real widthAt: modelData.plain + (modelData.final - modelData.plain) * t
                        readonly property real widthDrawn: modelData.plain + (modelData.final - modelData.plain) * step

                        objectName: "posterSlot"
                        width: t === step ? word.implicitWidth : word.implicitWidth * widthAt / Math.max(1, widthDrawn)
                        height: parent.height

                        Text {
                            id: word

                            readonly property color ink: slot.modelData.style.accent ? Theme.primary : Theme.text

                            objectName: "posterWord"
                            height: parent.height
                            lineHeight: parent.height
                            lineHeightMode: Text.FixedHeight
                            verticalAlignment: Text.AlignVCenter
                            text: slot.modelData.text
                            textFormat: Text.PlainText
                            font.family: Theme.fontFamily
                            font.pixelSize: slot.sizeDrawn
                            font.letterSpacing: poster.letterSpacing
                            font.weight: slot.axes.weight
                            font.variableAxes: ({
                                "wdth": slot.axes.width,
                                "ROND": slot.axes.round,
                                "slnt": slot.axes.slant
                            })
                            color: Qt.tint(poster.restColor, Qt.rgba(ink.r, ink.g, ink.b, Math.max(0, Math.min(1, slot.t))))

                            transform: Scale {
                                origin.y: slot.height / 2
                                xScale: slot.width / Math.max(1, word.implicitWidth)
                                yScale: slot.sizeAt / Math.max(1, slot.sizeDrawn)
                            }

                        }

                    }

                }

            }

        }

    }

    Behavior on progress {
        enabled: app.motion

        NumberAnimation {
            objectName: "posterLineMotion"
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

}


import QtQuick
import QtQuick.Controls
import "../material"

Item {
    id: root

    readonly property int activeIndex: app.lyricIndex
    readonly property bool ready: app.lyricLines.length > 0 && !app.lyricsBusy
    readonly property int lineSize: Math.max(28, Math.min(72, Math.round(width / 22)))
    readonly property real restingScale: 0.62
    property real fill: 0

    function resync() {
        sweep.stop();
        const measured = app.lyricProgress;
        if (measured < 0) {
            fill = 0;
            return ;
        }
        fill = measured;
        if (!app.playing || !app.motion)
            return ;

        const remaining = (1 - measured) * app.lyricSpan / Math.max(0.1, app.externalPlayback ? 1 : app.playbackRate);
        if (remaining <= 16) {
            fill = 1;
            return ;
        }
        sweep.duration = remaining;
        sweep.start();
    }

    objectName: "singAlong"
    Component.onCompleted: resync()
    onVisibleChanged: resync()

    NumberAnimation {
        id: sweep

        target: root
        property: "fill"
        to: 1
        easing.type: Easing.Linear
    }

    Connections {
        function onPositionChanged() {
            root.resync();
        }

        function onLyricIndexChanged() {
            root.resync();
        }

        function onPlaybackChanged() {
            root.resync();
        }

        function onSeeked() {
            root.resync();
        }

        function onLyricsChanged() {
            root.resync();
        }

        target: app
    }

    ListView {
        MSmoothWheel {}
        id: lines

        function centre() {
            Qt.callLater(function() {
                if (lines.visible && root.activeIndex >= 0)
                    lines.positionViewAtIndex(root.activeIndex, ListView.Center);

            });
        }

        objectName: "singAlongLines"
        anchors.fill: parent
        anchors.leftMargin: 48
        anchors.rightMargin: 48
        anchors.bottomMargin: waiting.visible ? waiting.height + 16 : 0
        visible: root.ready
        clip: true
        spacing: Math.round(root.lineSize * 0.1)
        model: app.lyricLines
        reuseItems: true
        cacheBuffer: 200
        boundsBehavior: Flickable.StopAtBounds
        interactive: false
        topMargin: height * 0.34
        bottomMargin: height * 0.5
        currentIndex: root.activeIndex
        preferredHighlightBegin: height * 0.38
        preferredHighlightEnd: height * 0.46
        highlightRangeMode: ListView.ApplyRange
        highlightFollowsCurrentItem: false
        Component.onCompleted: centre()
        onCountChanged: centre()
        onVisibleChanged: {
            if (visible) {
                centre();
            }
        }

        highlight: Item {
            y: lines.currentItem ? lines.currentItem.y : 0

            Behavior on y {
                enabled: app.motion

                NumberAnimation {
                    objectName: "singAlongHighlightMotion"
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

            }

        }

        delegate: Item {
            id: line

            required property var modelData
            required property int index
            readonly property bool current: index === root.activeIndex
            readonly property bool past: root.activeIndex >= 0 && index < root.activeIndex

            width: lines.width
            implicitHeight: body.implicitHeight
            scale: current ? 1 : root.restingScale
            transformOrigin: Item.Center

            Text {
                id: body

                objectName: line.current ? "singAlongCurrent" : "singAlongLine"
                width: parent.width
                text: line.modelData.text || "…"
                font.family: Theme.fontFamily
                font.pixelSize: root.lineSize
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                lineHeight: 1.2
                color: line.current ? Theme.text : Theme.muted

                Behavior on color {
                    enabled: app.motion

                    ColorAnimation {
                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

            }

            Item {
                objectName: "singAlongFill"
                anchors.left: body.left
                anchors.top: body.top
                height: body.height
                width: line.current ? body.width * Math.max(0, Math.min(1, root.fill)) : line.past ? body.width : 0
                opacity: line.current ? 1 : 0
                visible: line.current || opacity > 0
                clip: true

                Text {
                    width: body.width
                    text: body.text
                    font: body.font
                    horizontalAlignment: body.horizontalAlignment
                    wrapMode: body.wrapMode
                    lineHeight: body.lineHeight
                    color: Theme.primary
                }

                Behavior on opacity {
                    enabled: app.motion

                    NumberAnimation {
                        id: fillFadeAnimation

                        duration: Theme.springEffectsMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springEffects
                    }

                }

            }

            Behavior on scale {
                enabled: app.motion

                NumberAnimation {
                    objectName: "singAlongScaleMotion"
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

            }

        }

    }

    Column {
        id: waiting

        objectName: "singAlongWaiting"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        spacing: 12
        visible: root.ready && root.activeIndex < 0

        KanadeText {
            objectName: "singAlongCue"
            scaled: true
            anchors.horizontalCenter: parent.horizontalCenter
            text: app.lyricGapSeconds > 0 ? "Lyrics in " + app.lyricGapSeconds + " s" : "♪"
            color: Theme.muted
            font.pixelSize: Math.max(14, Math.round(root.lineSize * 0.3))
        }

    }

    MLoadingIndicator {
        anchors.centerIn: parent
        running: app.lyricsBusy
        label: "Loading lyrics"
    }

    KanadeText {
        objectName: "singAlongUnavailable"
        anchors.centerIn: parent
        visible: !root.ready && !app.lyricsBusy
        text: "No timed lyrics for this song"
        color: Theme.muted
        font.pixelSize: Theme.bodyLarge
    }

}

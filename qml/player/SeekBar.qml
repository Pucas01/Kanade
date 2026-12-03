import QtQuick
import QtQuick.Controls
import QtQuick.Shapes
import "../material"

Slider {
    id: s

    readonly property bool handlesArrowKeys: true
    readonly property real handleHeight: Math.min(Theme.sliderHandleHeight.xsmall, height)
    property bool volumeMode: false
    property color inactiveColor: Theme.secondaryContainer
    readonly property real thumbWidth: Theme.sliderHandle
    readonly property real thumbCenter: visualPosition * (availableWidth - thumbWidth) + thumbWidth / 2
    readonly property real trackGap: Theme.sliderGap
    readonly property real trackHeight: Theme.sliderTrack.xsmall
    property bool fineSeeking: false
    property real fineValue: 0
    readonly property bool interacting: pressed || fineSeeking
    readonly property real previewValue: (interacting || (visualFocus && !seekHover.hovered)) ? value : from + (to - from) * Math.max(0, Math.min(1, (seekHover.point.position.x - leftPadding - thumbWidth / 2) / Math.max(1, availableWidth - thumbWidth)))
    readonly property string previewLine: {
        app.lyricLines;
        app.lyricOffset;
        return !volumeMode && (seekHover.hovered || interacting || visualFocus) ? app.previewLyric(previewValue) : "";
    }

    objectName: "seekBar"
    stepSize: volumeMode ? app.volumeStep / 100 : 5000
    implicitHeight: Theme.sliderHandleHeight.xsmall
    wheelEnabled: volumeMode
    from: 0
    to: volumeMode ? 1 : Math.max(1, app.duration)
    value: volumeMode ? app.volume : fineSeeking ? fineValue : app.position
    enabled: volumeMode || app.duration > 0
    onMoved: {
        if (volumeMode)
            app.volume = value;
        else
            app.seek(value);
    }
    Accessible.name: volumeMode ? "Volume" : "Playback position"
    Accessible.description: volumeMode ? "Volume" : "Hold Shift and drag for precise seeking. Shift and arrow keys seek by 100 milliseconds."
    Keys.onLeftPressed: (event) => {
        if (!volumeMode && (event.modifiers & Qt.ShiftModifier)) {
            app.seek(app.position - 100);
            event.accepted = true;
        } else {
            event.accepted = false;
        }
    }
    Keys.onRightPressed: (event) => {
        if (!volumeMode && (event.modifiers & Qt.ShiftModifier)) {
            app.seek(app.position + 100);
            event.accepted = true;
        } else {
            event.accepted = false;
        }
    }
    Keys.onEscapePressed: (event) => {
        if (fineSeeking) {
            fineSeeking = false;
            event.accepted = true;
        } else {
            event.accepted = false;
        }
    }
    hoverEnabled: true

    MouseArea {
        property real anchorX: 0
        property real anchorValue: 0

        anchors.fill: parent
        enabled: !s.volumeMode && s.enabled
        acceptedButtons: Qt.LeftButton
        onPressed: (mouse) => {
            if (!(mouse.modifiers & Qt.ShiftModifier)) {
                mouse.accepted = false;
                return ;
            }
            anchorX = mouse.x;
            anchorValue = app.position;
            s.fineValue = anchorValue;
            s.fineSeeking = true;
            s.forceActiveFocus();
        }
        onPositionChanged: (mouse) => {
            if (s.fineSeeking)
                s.fineValue = Math.max(s.from, Math.min(s.to, anchorValue + (mouse.x - anchorX) * (s.to - s.from) / Math.max(1, s.availableWidth) * 0.1));

        }
        onReleased: {
            if (s.fineSeeking) {
                app.seek(Math.round(s.fineValue));
                s.fineSeeking = false;
            }
        }
        onCanceled: s.fineSeeking = false
    }

    MTooltip {
        visible: s.volumeMode && s.hovered
        text: Math.round(app.volume * 100) + "%"
        delay: 180
    }

    HoverHandler {
        id: seekHover
    }

    WheelHandler {
        property real carried: 0

        enabled: !s.volumeMode && s.enabled && app.duration > 0
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (event) => {
            const ticks = (event.angleDelta.y || event.angleDelta.x) / 120;
            carried += ticks;
            const whole = carried > 0 ? Math.floor(carried) : Math.ceil(carried);
            if (!whole)
                return ;

            carried -= whole;
            app.seek(Math.max(0, Math.min(app.duration, app.position + whole * 5000)));
        }
    }

    ToolTip {
        objectName: "seekPreview"
        visible: !s.volumeMode && s.enabled && s.visible && (seekHover.hovered || s.interacting || s.visualFocus)
        delay: s.interacting || s.visualFocus ? 0 : 180
        timeout: -1
        x: Math.max(0, Math.min(s.width - width, ((s.interacting || (s.visualFocus && !seekHover.hovered)) ? s.thumbCenter : seekHover.point.position.x) - width / 2))
        y: -height - 12
        width: s.previewLine ? Math.min(280, Math.max(120, s.width)) : 76
        padding: 10

        contentItem: Column {
            spacing: 4

            KanadeText {
                width: parent.width
                text: app.formatTime(s.previewValue)
                color: Theme.inverseSurfaceText
                font.pixelSize: Theme.labelLarge
                labelRole: true
                horizontalAlignment: Text.AlignHCenter
            }

            KanadeText {
                width: parent.width
                visible: !!s.previewLine
                text: s.previewLine
                color: Theme.inverseSurfaceText
                font.pixelSize: Theme.bodySmall
                wrapMode: Text.Wrap
                maximumLineCount: 2
                horizontalAlignment: Text.AlignHCenter
            }

        }

        background: Rectangle {
            objectName: "seekPreviewContainer"
            color: Theme.inverseSurface
            radius: Theme.shapeFull(height)
        }

    }

    background: Item {
        id: track

        x: s.leftPadding
        y: s.topPadding + (s.availableHeight - height) / 2
        width: s.availableWidth
        height: s.trackHeight

        Rectangle {
            objectName: "seekInactiveTrack"
            x: Math.min(parent.width, s.thumbCenter + s.thumbWidth / 2 + s.trackGap)
            width: parent.width - x
            height: parent.height
            radius: Theme.shapeFull(height)
            topLeftRadius: 2
            bottomLeftRadius: 2
            color: s.enabled ? s.inactiveColor : Theme.sliderQuiet(Theme.disabledTrackOpacity)
        }

        Rectangle {
            objectName: "seekActiveTrack"
            visible: s.volumeMode
            width: Math.max(0, s.thumbCenter - s.thumbWidth / 2 - s.trackGap)
            height: parent.height
            radius: Theme.shapeFull(height)
            topRightRadius: 2
            bottomRightRadius: 2
            color: s.enabled ? Theme.primary : Theme.sliderQuiet(Theme.disabledContentOpacity)
        }

        Item {
            id: played

            objectName: "playedWave"
            visible: !s.volumeMode
            width: Math.max(0, s.thumbCenter - s.thumbWidth / 2 - s.trackGap)
            height: track.height
            clip: true
            layer.enabled: true
            layer.smooth: true

            Shape {
                id: wave

                property real amplitude: app.playing ? 3 : 1

                objectName: "seekWave"
                width: track.width + 28
                height: track.height
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Theme.primary
                    strokeWidth: 3
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap

                    PathPolyline {
                        path: {
                            if (s.volumeMode)
                                return [];

                            const mid = s.trackHeight / 2;
                            let points = [];
                            for (let x = 0; x <= wave.width + 3; x += 3) points.push(Qt.point(x, mid + wave.amplitude * Math.sin(x * Math.PI / 14)))
                            return points;
                        }
                    }

                }

                XAnimator {
                    objectName: "seekWaveMotion"
                    target: wave
                    from: 0
                    to: -28
                    duration: 1000
                    loops: Animation.Infinite
                    running: !s.volumeMode && app.playing && app.motion && s.visible && played.width > 0 && s.Window.window && s.Window.window.visible && s.Window.window.visibility !== Window.Minimized
                }

                Behavior on amplitude {
                    NumberAnimation {
                        duration: Theme.normal
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.effectsCurve
                    }

                }

            }

        }

        Rectangle {
            objectName: "seekStop"
            x: parent.width - Theme.sliderStop - Theme.sliderGap
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.sliderStop
            height: Theme.sliderStop
            radius: Theme.shapeFull(height)
            color: s.enabled ? Theme.primary : Theme.sliderQuiet(Theme.disabledContentOpacity)
            visible: s.thumbCenter + s.thumbWidth / 2 + s.trackGap < x
        }

    }

    handle: Item {
        x: s.leftPadding + s.visualPosition * (s.availableWidth - Theme.sliderHandle)
        y: s.topPadding + (s.availableHeight - height) / 2
        width: Theme.sliderHandle
        height: s.handleHeight

        Rectangle {
            objectName: "seekHandle"
            anchors.centerIn: parent
            width: s.interacting || s.visualFocus ? Theme.sliderHandlePressed : Theme.sliderHandle
            height: parent.height
            radius: Theme.shapeFull(width)
            color: s.enabled ? Theme.primary : Theme.sliderQuiet(Theme.disabledContentOpacity)

            Behavior on width {
                enabled: app.motion

                NumberAnimation {
                    duration: Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastEffects
                }

            }

        }

        MFocusRing {
            objectName: "sliderFocusRing"
            targetRadius: Theme.shapeFull(parent.width)
            visible: s.visualFocus
        }

    }

}

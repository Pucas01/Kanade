import QtQuick
import QtQuick.Controls
import "../player"

AbstractButton {

    id: control

    property string symbol: ""
    property string tip: text
    property string size: "small"
    property string iconWidth: "uniform"
    readonly property var iconSpaces: Theme.iconButtonSpace[size] || [4, 8, 14]
    readonly property real iconSpace: iconSpaces[iconWidth === "narrow" ? 0 : iconWidth === "wide" ? 2 : 1]
    readonly property real sizedSquareWidth: sizedHeight + 2 * (iconSpace - iconSpaces[1])
    readonly property real sizedHeight: text.length ? (Theme.buttonHeights[size] || 40) : (Theme.iconButtonHeights[size] || 40)
    readonly property real sizedIcon: text.length ? (Theme.buttonIcon[size] || 20) : (Theme.iconButtonIcon[size] || 24)
    readonly property real sizedGap: Theme.buttonGap[size] || 8
    readonly property real sizedSquare: Theme.buttonSquare[size] || Theme.shapeMedium
    readonly property real sizedPressed: Theme.buttonPressed[size] || Theme.shapeSmall
    readonly property real sizedOutline: Theme.buttonOutline[size] || 1
    property real contentInset: Theme.buttonInset[size] || 16
    property real labelSize: Theme.buttonLabel[size] || Theme.labelLarge
    property string labelTypeRole: Theme.buttonLabelRole[size] || "labelLarge"
    property string trailingSymbol: ""
    property bool leftAligned: false
    property bool filled: false
    property bool tonal: false
    property bool elevated: false
    property bool outlined: false
    property bool selected: false
    property bool toggle: false
    property bool square: false
    property real groupPress: 0
    property real groupExpansion: 0
    property bool grouped: false
    property string materialShape: ""
    property string selectedMaterialShape: ""
    property real shapePulse: 0
    readonly property bool shaped: materialShape.length > 0
    property bool morphPlayback: false
    property bool busy: false
    property bool confirmed: false
    readonly property bool needsTooltip: tip.length > 0 && (!text.length || tip !== text || buttonLabel.truncated)
    property int tooltipRearm: 0
    property real startRadius: 0
    property real endRadius: 0
    readonly property real opticalShift: Theme.opticalShift(startRadius, endRadius)
    readonly property bool dimmed: !enabled && !busy
    readonly property bool hasContainer: filled || tonal || elevated || (selected && !toggle)
    property color ambientInk: Theme.text
    property color ink: dimmed ? (text.length && !tonal ? Theme.muted : Theme.text) : filled ? Theme.primaryText : elevated ? Theme.primary : outlined ? Theme.muted : tonal ? (toggle && selected ? Theme.secondaryText : Theme.secondaryContainerText) : toggle ? (selected ? Theme.primary : ambientInk) : selected ? Theme.primary : text.length && !leftAligned ? Theme.primary : ambientInk
    readonly property real touchTarget: Math.max(Theme.minimumTarget, sizedHeight)
    readonly property real alignedLeadRoom: (symbol.length || busy ? sizedIcon + sizedGap + 8 : 0) + contentInset
    readonly property real alignedTrailRoom: trailingSymbol.length ? 36 : 18

    function confirm() {
        confirmed = true;
        confirmation.restart();
    }

    onVisibleChanged: {
        if (!visible) {
            confirmation.stop();
            confirmed = false;
        }
    }
    onDownChanged: {
        if (down && needsTooltip) {
            tooltipRearm = visualFocus ? 2 : 1;
        }
    }
    onHoveredChanged: {
        if (!hovered && tooltipRearm === 1) {
            tooltipRearm = 0;
        }
    }
    onVisualFocusChanged: {
        if (!visualFocus && tooltipRearm === 2) {
            tooltipRearm = 0;
        }
    }
    implicitWidth: (text.length ? buttonLabel.implicitWidth + (leftAligned ? alignedLeadRoom + alignedTrailRoom : (symbol.length || busy ? control.sizedIcon + control.sizedGap : 0) + control.contentInset * 2) : Math.max(Theme.minimumTarget, Math.round(control.sizedSquareWidth))) + groupExpansion
    implicitHeight: control.touchTarget
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: tip
    Accessible.description: busy ? "Loading" : confirmed ? "Added to queue" : ""
    scale: down && !grouped ? 0.96 : 1

    Timer {
        id: confirmation

        interval: 1100
        onTriggered: control.confirmed = false
    }

    Loader {
        id: tooltipLoader

        readonly property bool wanted: control.tooltipRearm === 0 && (control.hovered || control.visualFocus) && control.needsTooltip

        function releaseIfIdle() {
            if (!wanted && (!item || !item.visible))
                active = false;

        }

        active: false
        onWantedChanged: {
            if (wanted)
                active = true;
            else
                releaseIfIdle();
        }
        Component.onCompleted: {
            if (wanted) {
                active = true;
            }
        }

        sourceComponent: MTooltip {
            objectName: "buttonTip"
            parent: control
            visible: tooltipLoader.wanted
            onClosed: Qt.callLater(tooltipLoader.releaseIfIdle)
            delay: 650
            text: control.tip
        }

    }

    MFocusRing {
        objectName: "buttonFocusRing"
        target: control.background
        targetRadius: control.background.radius
        visible: control.visualFocus && !control.shaped
    }

    Loader {
        z: -0.5
        active: control.shaped
        x: control.background.x
        y: control.background.y
        width: control.background.width
        height: control.background.height

        sourceComponent: Item {
            property real morph: control.toggle && control.selected ? 1 : 0
            property real stateLayer: control.down || control.visualFocus ? Theme.pressedOpacity : control.hovered ? Theme.hoverOpacity : 0

            MShape {
                objectName: "buttonShape"
                anchors.fill: parent
                shape: control.materialShape
                toShape: control.selectedMaterialShape || control.materialShape
                progress: parent.morph
                pulse: control.shapePulse * parent.morph
                color: Qt.tint(control.background.color, Qt.rgba(control.ink.r, control.ink.g, control.ink.b, parent.stateLayer))
            }

            Loader {
                anchors.fill: parent
                anchors.margins: -Theme.focusRingOutset
                active: control.visualFocus

                sourceComponent: MShape {
                    objectName: "buttonShapeFocusRing"
                    shape: control.materialShape
                    toShape: control.selectedMaterialShape || control.materialShape
                    progress: parent.parent.morph
                    pulse: control.shapePulse * parent.parent.morph
                    color: "transparent"
                    strokeColor: Theme.focusRing
                    strokeWidth: Theme.focusRingWidth
                }

            }

            Behavior on morph {
                enabled: app.motion

                NumberAnimation {
                    objectName: "buttonShapeMorph"
                    duration: Theme.springEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springEffects
                }

            }

            Behavior on stateLayer {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

    }

    background: Rectangle {
        visible: !control.shaped
        width: control.text.length ? control.width : Math.min(control.width, Math.round(control.sizedSquareWidth) + control.groupExpansion)
        height: Math.min(control.height, control.sizedHeight)
        x: (control.width - width) / 2
        y: (control.height - height) / 2
        radius: control.down ? control.sizedPressed : control.square !== (control.toggle && control.selected) ? control.sizedSquare : Theme.shapeFull(Math.min(width, height))
        color: control.dimmed ? (control.hasContainer ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, control.tonal && control.text.length ? Theme.disabledSurfaceOpacity : Theme.disabledContainerOpacity) : "transparent") : control.filled ? Theme.primary : control.elevated ? Theme.surfaceLow : control.tonal ? (control.toggle && control.selected ? Theme.secondary : Theme.secondaryContainer) : control.selected && !control.toggle ? Theme.high : Theme.clear(Theme.secondaryContainer)
        border.color: control.outlined && !control.dimmed ? Theme.outlineVariant : control.outlined ? Qt.rgba(Theme.outlineVariant.r, Theme.outlineVariant.g, Theme.outlineVariant.b, Theme.disabledContainerOpacity) : "transparent"
        border.width: control.outlined ? control.sizedOutline : 2

        MElevation {
            anchors.fill: parent
            radius: parent.radius
            level: control.elevated && !control.dimmed ? (control.hovered && !control.down ? 2 : 1) : 0
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: control.ink
            opacity: control.down || control.visualFocus ? Theme.pressedOpacity : control.hovered ? Theme.hoverOpacity : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

        }

        Behavior on radius {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springEffectsMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springEffects
            }

        }

    }

    contentItem: Item {
        opacity: control.dimmed ? Theme.disabledContentOpacity : 1

        Row {
            id: contentRow

            anchors.verticalCenter: parent.verticalCenter
            x: (control.leftAligned ? control.contentInset : (parent.width - width) / 2) + control.opticalShift
            spacing: control.sizedGap

            Item {
                width: control.sizedIcon
                height: control.sizedIcon
                visible: control.symbol.length > 0 || control.busy
                anchors.verticalCenter: parent.verticalCenter

                Icon {
                    anchors.centerIn: parent
                    size: control.sizedIcon
                    besideText: control.text.length ? control.labelSize : 0
                    visible: !control.busy && !playbackGlyph.active
                    name: control.confirmed ? "check" : control.symbol
                    ink: control.ink
                    fill: control.selected ? 1 : 0
                }

                Loader {
                    id: playbackGlyph

                    anchors.centerIn: parent
                    active: control.morphPlayback && !control.busy && !control.confirmed && (control.symbol === "play" || control.symbol === "pause")

                    sourceComponent: PlaybackGlyph {
                        paused: control.symbol === "pause"
                        ink: control.ink
                        size: control.sizedIcon
                    }

                }

                Loader {
                    anchors.fill: parent
                    active: control.busy

                    sourceComponent: MLoadingIndicator {
                        objectName: "buttonSpinner"
                        running: control.busy
                        ink: control.ink
                        trackColor: "transparent"
                        label: "Loading"
                        Accessible.ignored: true
                    }

                }

            }

            KanadeText {
                id: buttonLabel

                visible: control.text.length > 0
                text: control.text
                color: control.ink
                font.pixelSize: control.labelSize
                labelRole: true
                typeRole: control.labelTypeRole
                width: control.leftAligned ? Math.max(0, control.width - control.alignedLeadRoom - control.alignedTrailRoom) : implicitWidth
                elide: Text.ElideRight
                anchors.verticalCenter: parent.verticalCenter
            }

        }

        Loader {
            active: control.trailingSymbol.length > 0
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            sourceComponent: Icon {
                objectName: "buttonTrailingIcon"
                besideText: control.text.length ? control.labelSize : 0
                name: control.trailingSymbol
                ink: control.ink
                Accessible.ignored: true
            }

        }

    }

    Behavior on scale {
        enabled: app.motion

        NumberAnimation {
            duration: Theme.springEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springEffects
        }

    }

}

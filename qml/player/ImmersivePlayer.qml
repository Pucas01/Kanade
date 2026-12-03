import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../library"
import "../material"

Item {
    id: player

    property alias artwork: immersiveArt
    property string preferredLayout: "split"
    property bool externalModalOpen: false
    readonly property bool popupVisible: immersiveVolume.popupVisible || layoutMenu.visible
    readonly property bool volumePopupVisible: immersiveVolume.popupVisible
    readonly property bool hasLyrics: !!app.lyrics || app.lyricLines.length > 0
    readonly property bool hasTimedLyrics: app.lyricLines.length > 0
    readonly property string effectiveLayout: preferredLayout === "visualizer" || preferredLayout === "motion" ? preferredLayout : preferredLayout === "singalong" ? (hasTimedLyrics ? "singalong" : "artwork") : hasLyrics && ["split", "lyrics"].indexOf(preferredLayout) >= 0 ? preferredLayout : "artwork"
    readonly property bool coverAlone: displayedLayout === "artwork" || displayedLayout === "visualizer"
    readonly property bool visualizing: displayedLayout === "visualizer"
    readonly property bool motionLayout: displayedLayout === "motion"
    readonly property real visualizerScale: 1.5
    readonly property var visualizerShapes: ["cookie12Sided", "cookie9Sided", "cookie7Sided", "cookie6Sided", "cookie4Sided", "sunny", "verySunny", "softBurst", "clover8Leaf", "clover4Leaf", "flower", "puffyDiamond"]
    property string visualizerShape: visualizerShapes[0]
    property string visualizerNextShape: ""
    property real visualizerMorph: 0
    property string displayedLayout: effectiveLayout
    property bool ready: false
    property bool autoHideControls: false
    property bool controlsShown: true
    readonly property bool keyboardFocus: hasKeyboardFocus(player.Window.window ? player.Window.window.activeFocusItem : null)
    readonly property bool hideBlocked: !(autoHideControls || motionLayout) || !player.Window.window || !player.Window.window.active || !app.playing || app.buffering || externalModalOpen || popupVisible || immersiveLyrics.searchOpen || keyboardFocus
    property bool coverHidden: false
    property real detailsOpacity: coverHidden || (motionLayout && !controlsShown) ? 0 : 1
    readonly property var artistTarget: app.relatedCollection(app.current, "artist")
    readonly property var albumTarget: app.relatedCollection(app.current, "album")
    readonly property real coverColumnWidth: Math.max(200, width * (coverAlone ? 0.55 : motionLayout ? 0.5 : 0.34))
    readonly property real detailsMeasure: Math.min(520, coverColumn.width)
    readonly property bool detailsCentred: coverAlone
    readonly property real coverInset: detailsCentred || motionLayout ? 0 : Math.max(0, (coverSlot.width - immersiveArt.width) / 2)
    readonly property real detailsWidth: detailsCentred ? detailsMeasure : Math.min(520, coverColumn.width - coverInset)
    readonly property int detailsAlignment: detailsCentred ? Qt.AlignHCenter : Qt.AlignLeft
    readonly property real coverGap: width < 600 ? Theme.spaceLarge : Theme.spaceExtraLarge
    readonly property real lyricMeasure: 760
    readonly property real coverSize: immersiveArt.width
    readonly property real bottomChrome: controlsShown ? transport.height + seekRow.height + shell.spacing + shell.anchors.margins : 0
    property bool coverflow: false
    property bool motionLyrics: true
    readonly property bool motionLyricShown: motionLayout && motionLyrics && hasTimedLyrics
    readonly property real coverflowReserve: Math.round(Math.max(72, Math.min(104, (Window.window ? Window.window.height : 800) * 0.11))) + 58
    readonly property real coverflowCoverBudget: (Window.window ? Window.window.height : height) - 2 * (width < 600 ? 16 : 24) - topControls.implicitHeight - transport.implicitHeight - seekRow.implicitHeight - coverflowReserve - 4 * shell.spacing - title.implicitHeight - (detailsCentred ? coverGap : 0) - 2 * 48
    readonly property bool coverflowVisible: coverflow && app.queue.count > 0 && (displayedLayout === "lyrics" || displayedLayout === "singalong" || motionLayout || coverflowCoverBudget / (visualizing ? visualizerScale : 1) >= 160)

    signal exitRequested()
    signal speedRequested()
    signal timingRequested()
    signal artworkRequested()
    signal autoHideRequested(bool enabled)
    signal layoutRequested(string layout)
    signal queueRequested()
    signal collectionRequested(var item)
    signal coverflowRequested(bool enabled)
    signal motionLyricsRequested(bool enabled)

    function visualizerShapeWait() {
        return 8000 + Math.round(Math.random() * 8000);
    }

    function hasKeyboardFocus(item) {
        for (let p = item; p && p !== player; p = p.parent) if (p.visualFocus === true || p.handlesTextInput === true) {
            return true;
        }
        return false;
    }

    function wake() {
        controlsShown = true;
        idle.restart();
    }

    function showLyricsSearch() {
        if (["artwork", "singalong", "visualizer", "motion"].indexOf(preferredLayout) >= 0)
            layoutRequested("lyrics");

        immersiveLyrics.openSearch();
        wake();
    }

    objectName: "immersivePlayer"
    onVisualizingChanged: {
        visualizerShapeMorph.stop();
        visualizerNextShape = "";
        visualizerMorph = 0;
        visualizerShape = visualizerShapes[0];
    }
    onDisplayedLayoutChanged: {
        if (displayedLayout === "lyrics" && immersiveLyrics.searchOpen) {
            immersiveLyrics.openSearch();
        }
    }
    onHideBlockedChanged: wake()
    onEffectiveLayoutChanged: {
        layoutChange.stop();
        if (!ready || !app.motion) {
            displayedLayout = effectiveLayout;
            body.opacity = 1;
        } else {
            layoutChange.start();
        }
    }
    Component.onCompleted: {
        ready = true;
        displayedLayout = effectiveLayout;
        forceActiveFocus();
        wake();
    }
    Keys.onPressed: (event) => {
        wake();
        event.accepted = false;
    }

    TrackPresentation {
        id: presentation
    }

    Timer {
        id: visualizerShapeTimer

        objectName: "visualizerShapeTimer"
        interval: player.visualizerShapeWait()
        running: player.visualizing && app.playing && app.motion && player.visible && !!player.Window.window && player.Window.window.visible && player.Window.window.visibility !== Window.Minimized && !visualizerShapeMorph.running
        onTriggered: {
            const others = player.visualizerShapes.filter((name) => {
                return name !== player.visualizerShape;
            });
            player.visualizerNextShape = others[Math.floor(Math.random() * others.length)];
            interval = player.visualizerShapeWait();
            visualizerShapeMorph.restart();
        }
    }

    NumberAnimation {
        id: visualizerShapeMorph

        objectName: "visualizerShapeMorph"
        target: player
        property: "visualizerMorph"
        from: 0
        to: 1
        duration: Theme.springSlowSpatialMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.springSlowSpatial
        onFinished: {
            player.visualizerShape = player.visualizerNextShape;
            player.visualizerNextShape = "";
            player.visualizerMorph = 0;
        }
    }

    HoverHandler {
        property point previousPosition: Qt.point(-1, -1)

        onPointChanged: {
            if (!hovered)
                return ;

            const position = point.position;
            if (position.x === previousPosition.x && position.y === previousPosition.y)
                return ;

            previousPosition = position;
            player.wake();
        }
    }

    Timer {
        id: idle

        interval: 3500
        onTriggered: {
            if (!player.hideBlocked)
                player.controlsShown = false;

        }
    }

    Connections {
        function onSettingsChanged() {
            if (!app.motion) {
                layoutChange.stop();
                player.displayedLayout = player.effectiveLayout;
                body.opacity = 1;
            }
        }

        target: app
    }

    SequentialAnimation {
        id: layoutChange

        NumberAnimation {
            objectName: "immersiveFadeOutMotion"
            target: body
            property: "opacity"
            to: 0
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

        ScriptAction {
            script: player.displayedLayout = player.effectiveLayout
        }

        NumberAnimation {
            objectName: "immersiveFadeInMotion"
            target: body
            property: "opacity"
            to: 1
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

    AmbientBackdrop {
        anchors.fill: parent
        url: app.current.art || ""
        allowed: !player.motionLayout
    }

    MotionScene {
        anchors.fill: parent
        shown: player.motionLayout
        controlsShown: player.controlsShown
        topBand: shell.y + topControls.y + topControls.height
        bottomBand: Math.max(0, player.height - (shell.y + body.y + coverColumn.y + title.y) + (player.motionLyricShown ? motionLyric.reserve : 0))
        textShown: player.motionLyricShown
        textTop: shell.y + body.y + coverColumn.y + title.y - motionLyric.reserve
        textHeight: player.motionLyricShown ? motionLyric.reserve : 0
    }

    ColumnLayout {
        id: shell

        anchors.fill: parent
        anchors.margins: player.width < 600 ? 16 : 24
        spacing: 20

        RowLayout {
            id: topControls

            objectName: "immersiveTopControls"
            Layout.fillWidth: true
            opacity: player.controlsShown ? 1 : 0
            enabled: opacity > 0
            Accessible.ignored: opacity === 0

            MButton {
                objectName: "exitImmersiveButton"
                symbol: "back"
                tip: "Exit immersive · Esc"
                Accessible.ignored: topControls.opacity === 0
                onClicked: player.exitRequested()
            }

            Item {
                Layout.fillWidth: true
            }

            MButton {
                objectName: "immersiveLyricSearchButton"
                symbol: "search"
                tip: "Find in lyrics"
                enabled: player.hasLyrics
                Accessible.ignored: topControls.opacity === 0
                onClicked: player.showLyricsSearch()
            }

            MButton {
                symbol: "heart"
                selected: app.liked
                tip: app.liked ? "Unlike" : "Like"
                enabled: app.currentIndex >= 0
                Accessible.ignored: topControls.opacity === 0
                onClicked: app.toggleLike(app.current)
            }

            MButton {
                id: layoutButton

                objectName: "immersiveLayoutButton"
                symbol: "more"
                tip: "More actions"
                selected: layoutMenu.visible
                Accessible.ignored: topControls.opacity === 0
                onClicked: layoutMenu.popup(layoutButton, width - layoutMenu.width, height + 4)
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.normal
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.effectsCurve
                }

            }

        }

        RowLayout {
            id: body

            readonly property bool lyricMeasureFits: shell.width >= player.lyricMeasure + 2 * spacing

            objectName: "immersiveBody"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            spacing: Math.max(24, player.width * 0.055)

            Item {
                Layout.fillWidth: true
                visible: player.coverAlone
            }

            ColumnLayout {

                id: coverColumn

                visible: player.displayedLayout !== "lyrics" && player.displayedLayout !== "singalong"
                Layout.preferredWidth: player.coverColumnWidth
                Layout.minimumWidth: player.coverColumnWidth
                Layout.maximumWidth: player.coverColumnWidth
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                spacing: 0

                Item {
                    id: coverSlot

                    objectName: "immersiveCoverSlot"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 0

                    Loader {
                        id: spectrumRing

                        active: player.visualizing
                        anchors.centerIn: immersiveArt
                        width: immersiveArt.width + 2 * Math.floor((Math.min(parent.width, parent.height) - immersiveArt.width) / 2)
                        height: width

                        sourceComponent: SpectrumRing {
                            shape: immersiveArt.shape
                            toShape: immersiveArt.toShape
                            morph: immersiveArt.morph
                            coverSize: immersiveArt.width
                            running: app.playing
                        }

                    }

                    Artwork {
                        id: immersiveArt

                        objectName: "immersiveArtwork"
                        anchors.centerIn: parent
                        visible: !player.motionLayout
                        width: Math.max(80, player.visualizing ? Math.floor(Math.min(parent.width, parent.height) / player.visualizerScale) : Math.min(parent.width, parent.height))
                        height: width
                        shape: player.visualizing ? player.visualizerShape : ""
                        toShape: player.visualizing ? player.visualizerNextShape : ""
                        morph: player.visualizerMorph
                        url: app.current.art || ""
                        motionUrl: app.currentMotionArt
                        crossfade: true
                        opacity: player.coverHidden ? 0 : 1
                        radius: Theme.shapeExtraLarge
                        pixels: 850
                        highResolution: true
                        fit: app.currentArtworkFit

                        AbstractButton {
                            anchors.fill: parent
                            Accessible.name: "View artwork"
                            focusPolicy: Qt.StrongFocus
                            onClicked: player.artworkRequested()

                            background: Item {
                                MFocusRing {
                                    visible: !immersiveArt.shape && parent.parent.visualFocus
                                    targetRadius: Theme.shapeExtraLarge
                                }

                                MShape {
                                    objectName: "immersiveArtworkFocusRing"
                                    anchors.fill: parent
                                    anchors.margins: -Theme.focusRingOutset
                                    visible: !!immersiveArt.shape && parent.parent.visualFocus
                                    shape: immersiveArt.shape || "circle"
                                    toShape: immersiveArt.toShape
                                    progress: immersiveArt.morph
                                    color: "transparent"
                                    strokeColor: Theme.focusRing
                                    strokeWidth: Theme.focusRingWidth
                                }

                            }

                        }

                    }

                }

                Item {
                    id: motionLyric

                    readonly property string current: {
                        const line = app.lyricLines[app.lyricIndex];
                        return line ? String(line.text || "").trim() : "";
                    }
                    property string shown: ""
                    property real rise: 0
                    readonly property real reserve: Math.max(3 * lyricText.lineHeight, lyricText.implicitHeight) + player.coverGap + Theme.space

                    function settle() {
                        lineChange.stop();
                        shown = current;
                        lyricText.opacity = 1;
                        rise = 0;
                    }

                    objectName: "motionLyricSlot"
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.min(player.lyricMeasure, coverColumn.width)
                    Layout.preferredHeight: 0
                    visible: player.motionLyricShown
                    onVisibleChanged: {
                        if (visible) {
                            settle();
                        }
                    }
                    onCurrentChanged: {
                        if (!visible)
                            return ;

                        if (!app.motion) {
                            settle();
                            return ;
                        }
                        lineChange.restart();
                    }

                    SequentialAnimation {
                        id: lineChange

                        NumberAnimation {
                            target: lyricText
                            property: "opacity"
                            to: 0
                            duration: Theme.springFastEffectsMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastEffects
                        }

                        ScriptAction {
                            script: {
                                motionLyric.shown = motionLyric.current;
                                motionLyric.rise = Theme.spaceMedium;
                            }
                        }

                        ParallelAnimation {
                            NumberAnimation {
                                target: lyricText
                                property: "opacity"
                                to: 1
                                duration: Theme.springFastEffectsMs
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.springFastEffects
                            }

                            NumberAnimation {
                                target: motionLyric
                                property: "rise"
                                to: 0
                                duration: Theme.springFastSpatialMs
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.springFastSpatial
                            }

                        }

                    }

                    KanadeText {
                        id: lyricText

                        objectName: "motionLyric"
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: player.coverGap
                        text: motionLyric.shown
                        visible: text.length > 0
                        typeRole: player.width < 900 ? "headlineMedium" : "displaySmall"
                        font.pixelSize: player.width < 900 ? Theme.headlineMedium : Theme.displaySmall
                        emphasized: true
                        color: Theme.text
                        wrapMode: Text.WordWrap
                        maximumLineCount: 3
                        elide: Text.ElideRight

                        transform: Translate {
                            y: motionLyric.rise
                        }

                    }

                }

                KanadeText {
                    id: title

                    objectName: "immersiveTitle"
                    text: presentation.shown.title || "Nothing playing"
                    opacity: presentation.fade * player.detailsOpacity
                    Layout.fillWidth: true
                    Layout.maximumWidth: player.detailsWidth
                    Layout.alignment: player.detailsAlignment
                    Layout.leftMargin: player.coverInset
                    Layout.topMargin: player.detailsCentred ? player.coverGap : 0
                    typeRole: player.width < 900 ? "titleLarge" : "headlineLarge"
                    emphasized: true
                    font.pixelSize: player.width < 900 ? Theme.titleLarge : Theme.headlineLarge
                    horizontalAlignment: player.detailsCentred ? Text.AlignHCenter : Text.AlignLeft
                    wrapMode: Text.WordWrap
                    elide: Text.ElideRight
                    maximumLineCount: 2
                    clip: true

                    transform: Translate {
                        x: presentation.offset
                    }

                }

                Item {
                    Layout.fillWidth: true
                    Layout.maximumWidth: player.detailsWidth
                    Layout.alignment: player.detailsAlignment
                    Layout.leftMargin: player.coverInset
                    Layout.topMargin: -8
                    implicitHeight: 48

                    AbstractButton {
                        objectName: "immersiveArtistButton"
                        x: player.detailsCentred ? (parent.width - width) / 2 : -12
                        width: player.detailsCentred ? Math.min(parent.width + 24, implicitContentWidth + 24) : parent.width + 24
                        height: parent.height
                        leftPadding: 12
                        rightPadding: 12
                        topPadding: 16
                        bottomPadding: 0
                        enabled: !!player.artistTarget.kind && presentation.shown.id === app.current.id && player.detailsOpacity > 0
                        Accessible.ignored: player.detailsOpacity === 0
                        focusPolicy: Qt.StrongFocus
                        Accessible.name: "Open artist \u00b7 " + (app.current.artist || "")
                        onClicked: player.collectionRequested(player.artistTarget)

                        Rectangle {
                            objectName: "immersiveArtistFocusRing"
                            x: -Theme.focusRingOutset
                            y: parent.topPadding - Theme.focusRingOutset
                            width: parent.width + Theme.focusRingOutset * 2
                            height: 32 + Theme.focusRingOutset * 2
                            radius: Theme.shapeMedium + Theme.focusRingOutset
                            color: "transparent"
                            border.width: Theme.focusRingWidth
                            border.color: Theme.focusRing
                            visible: parent.visualFocus
                        }

                        contentItem: KanadeText {
                            text: presentation.shown.artist || ""
                            font.pixelSize: Theme.bodyLarge
                            color: parent.hovered && parent.enabled ? Theme.primary : Theme.muted
                            opacity: presentation.fade * player.detailsOpacity
                        }

                        background: Item {
                            Rectangle {
                                y: parent.parent.topPadding
                                width: parent.width
                                height: 32
                                color: parent.parent.down ? Theme.high : parent.parent.hovered && parent.parent.enabled ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, Theme.hoverOpacity) : "transparent"
                                radius: Theme.shapeMedium
                            }

                        }

                    }

                }

                Item {
                    Layout.fillWidth: true
                    Layout.maximumWidth: player.detailsWidth
                    Layout.alignment: player.detailsAlignment
                    Layout.leftMargin: player.coverInset
                    implicitHeight: 48
                    visible: !!app.current.album

                    AbstractButton {
                        objectName: "immersiveAlbumButton"
                        x: player.detailsCentred ? (parent.width - width) / 2 : -12
                        width: player.detailsCentred ? Math.min(parent.width + 24, implicitContentWidth + 24) : parent.width + 24
                        height: parent.height
                        leftPadding: 12
                        rightPadding: 12
                        topPadding: 0
                        bottomPadding: 16
                        enabled: !!player.albumTarget.kind && presentation.shown.id === app.current.id && player.detailsOpacity > 0
                        Accessible.ignored: player.detailsOpacity === 0
                        focusPolicy: Qt.StrongFocus
                        Accessible.name: "Open album \u00b7 " + (app.current.album || "")
                        onClicked: player.collectionRequested(player.albumTarget)

                        Rectangle {
                            objectName: "immersiveAlbumFocusRing"
                            x: -Theme.focusRingOutset
                            y: parent.topPadding - Theme.focusRingOutset
                            width: parent.width + Theme.focusRingOutset * 2
                            height: 32 + Theme.focusRingOutset * 2
                            radius: Theme.shapeMedium + Theme.focusRingOutset
                            color: "transparent"
                            border.width: Theme.focusRingWidth
                            border.color: Theme.focusRing
                            visible: parent.visualFocus
                        }

                        contentItem: KanadeText {
                            text: presentation.shown.album || ""
                            font.pixelSize: Theme.labelLarge
                            labelRole: true
                            color: parent.hovered && parent.enabled ? Theme.primary : Theme.muted
                            opacity: presentation.fade * player.detailsOpacity
                        }

                        background: Item {
                            Rectangle {
                                y: parent.parent.topPadding
                                width: parent.width
                                height: 32
                                color: parent.parent.down ? Theme.high : parent.parent.hovered && parent.parent.enabled ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, Theme.hoverOpacity) : "transparent"
                                radius: Theme.shapeMedium
                            }

                        }

                    }

                }

            }

            Item {
                Layout.fillWidth: true
                visible: player.coverAlone
            }

            Item {
                Layout.fillWidth: true
                visible: player.displayedLayout === "lyrics" && body.lyricMeasureFits
            }

            Item {
                Layout.fillWidth: true
                visible: player.motionLayout
            }

            LyricsView {
                id: immersiveLyrics

                expanded: true
                visible: !player.coverAlone && !player.motionLayout && player.displayedLayout !== "singalong"
                Layout.fillWidth: player.displayedLayout !== "lyrics" || !body.lyricMeasureFits
                Layout.minimumWidth: 0
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                readingY: player.displayedLayout === "split" ? coverColumn.y + coverSlot.y + immersiveArt.y + immersiveArt.height / 2 - y : -1
                Layout.preferredWidth: player.displayedLayout === "lyrics" ? (body.lyricMeasureFits ? player.lyricMeasure : shell.width) : -1
                Layout.maximumWidth: player.displayedLayout === "lyrics" ? (body.lyricMeasureFits ? player.lyricMeasure : shell.width) : Infinity
                Layout.alignment: Qt.AlignHCenter
            }

            Item {
                Layout.fillWidth: true
                visible: player.displayedLayout === "lyrics" && body.lyricMeasureFits
            }

            SingAlong {
                id: immersiveSingAlong

                visible: player.displayedLayout === "singalong"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.fillHeight: true
                Layout.minimumHeight: 0
            }

        }

        Item {
            id: coverflowSlot

            Layout.fillWidth: true
            Layout.preferredHeight: player.coverflowReserve
            visible: player.coverflowVisible
            opacity: player.controlsShown ? 1 : 0
            enabled: opacity > 0

            Loader {
                id: upNext

                anchors.fill: parent
                active: coverflowSlot.opacity > 0 && player.coverflowVisible

                sourceComponent: ImmersiveCoverflow {
                    onShowAllRequested: player.queueRequested()
                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.normal
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.effectsCurve
                }

            }

        }

        RowLayout {
            id: transport

            readonly property string buttonSize: player.width >= 1200 && player.height >= 800 ? "large" : "medium"

            objectName: "immersiveTransport"
            Layout.alignment: Qt.AlignHCenter
            spacing: transportGroup.spacing
            opacity: player.controlsShown ? 1 : 0
            enabled: opacity > 0
            Accessible.ignored: opacity === 0

            MButton {
                objectName: "immersiveShuffleButton"
                symbol: "shuffle"
                toggle: true
                selected: app.shuffle
                tip: app.shuffle ? "Shuffle on" : "Shuffle off"
                Accessible.ignored: transport.opacity === 0
                onClicked: app.shuffle = !app.shuffle
            }

            MButtonGroup {
                id: transportGroup

                objectName: "immersiveTransportGroup"
                size: transport.buttonSize

                MButton {
                    objectName: "immersivePreviousButton"
                    symbol: "previous"
                    tonal: true
                    size: transport.buttonSize
                    iconWidth: "narrow"
                    tip: "Previous"
                    enabled: app.queue.count > 0
                    Accessible.ignored: transport.opacity === 0
                    onClicked: app.previous()
                }

                MButton {
                    objectName: "immersivePlayButton"
                    busy: app.buffering
                    morphPlayback: true
                    symbol: app.playing || app.resolving ? "pause" : "play"
                    filled: true
                    square: true
                    toggle: true
                    selected: app.playing || app.resolving
                    size: transport.buttonSize
                    iconWidth: "wide"
                    tip: app.playing || app.resolving ? "Pause" : "Play"
                    enabled: app.queue.count > 0
                    Accessible.ignored: transport.opacity === 0
                    onClicked: app.toggle()
                }

                MButton {
                    objectName: "immersiveNextButton"
                    symbol: "next"
                    tonal: true
                    size: transport.buttonSize
                    iconWidth: "narrow"
                    tip: "Next"
                    enabled: app.queue.count > 0
                    Accessible.ignored: transport.opacity === 0
                    onClicked: app.next()
                }

            }

            MButton {
                objectName: "immersiveRepeatButton"
                symbol: app.repeat === 2 ? "repeat_one" : "repeat"
                toggle: true
                selected: app.repeat > 0
                tip: app.repeat === 0 ? "Repeat off" : app.repeat === 1 ? "Repeat queue" : "Repeat song"
                Accessible.ignored: transport.opacity === 0
                onClicked: app.repeat = (app.repeat + 1) % 3
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.normal
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.effectsCurve
                }

            }

        }

        GridLayout {
            id: seekRow

            readonly property bool compact: player.width < 700

            objectName: "immersiveSeekRow"
            columns: compact ? 3 : 7
            columnSpacing: 12
            rowSpacing: 0
            Layout.fillWidth: true
            opacity: player.controlsShown ? 1 : 0
            enabled: opacity > 0
            Accessible.ignored: opacity === 0

            Item {
                visible: !seekRow.compact
                Layout.preferredWidth: seekTrailing.implicitWidth
                Layout.preferredHeight: 1
            }

            Item {
                visible: !seekRow.compact
                Layout.fillWidth: true
            }

            KanadeText {
                font.features: {
                    "tnum": 1
                }
                text: app.formatTime(app.position)
                color: Theme.muted
                font.pixelSize: Theme.labelMedium
                labelRole: true
                Layout.preferredWidth: 40
                Accessible.ignored: seekRow.opacity === 0
            }

            SeekBar {
                objectName: "immersiveSeek"
                Layout.fillWidth: true
                Layout.maximumWidth: 640
                Accessible.ignored: seekRow.opacity === 0
            }

            KanadeText {
                font.features: {
                    "tnum": 1
                }
                text: app.formatTime(app.duration)
                color: Theme.muted
                font.pixelSize: Theme.labelMedium
                labelRole: true
                Layout.preferredWidth: 40
                horizontalAlignment: Text.AlignRight
                Accessible.ignored: seekRow.opacity === 0
            }

            Item {
                visible: !seekRow.compact
                Layout.fillWidth: true
            }

            RowLayout {
                id: seekTrailing

                spacing: 12
                Layout.columnSpan: seekRow.compact ? 3 : 1
                Layout.alignment: Qt.AlignRight

                MButton {
                    objectName: "immersiveQueueButton"
                    symbol: "queue"
                    tip: player.externalModalOpen ? "" : "Queue \u00b7 Ctrl+L"
                    Accessible.name: "Queue \u00b7 Ctrl+L"
                    Accessible.ignored: seekRow.opacity === 0
                    onClicked: player.queueRequested()
                }

                Item {
                    id: volumeSlot

                    property real measuredWidth: 48
                    property real measuredHeight: 48

                    Layout.preferredWidth: measuredWidth
                    Layout.preferredHeight: measuredHeight

                    Loader {
                        id: immersiveVolume

                        readonly property bool popupVisible: item ? item.popupVisible : false

                        anchors.fill: parent
                        active: seekRow.opacity > 0
                        onLoaded: {
                            volumeSlot.measuredWidth = item.implicitWidth;
                            volumeSlot.measuredHeight = item.implicitHeight;
                        }

                        sourceComponent: VolumeControl {
                            showSlider: false
                        }

                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.normal
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.effectsCurve
                }

            }

        }

    }

    MMenu {
        id: layoutMenu

        objectName: "immersiveLayoutMenu"
        onClosed: {
            layoutButton.forceActiveFocus(Qt.PopupFocusReason);
            player.wake();
        }

        Repeater {
            model: [{
                "key": "artwork",
                "label": "Artwork"
            }, {
                "key": "lyrics",
                "label": "Lyrics"
            }, {
                "key": "split",
                "label": "Split"
            }, {
                "key": "singalong",
                "label": "Sing along"
            }, {
                "key": "visualizer",
                "label": "Visualizer"
            }, {
                "key": "motion",
                "label": "Motion"
            }]

            MMenuItem {
                required property var modelData

                objectName: "immersiveLayout_" + modelData.key
                text: modelData.label
                checkable: true
                enabled: modelData.key !== "singalong" || player.hasTimedLyrics
                checked: player.preferredLayout === modelData.key
                onTriggered: player.layoutRequested(modelData.key)
            }

        }

        MDivider {
        }

        MMenuItem {
            objectName: "immersiveSpeed"
            symbol: "speed"
            text: "Playback speed · " + Number(app.playbackRate.toFixed(2)) + "×"
            enabled: !app.externalPlayback
            onTriggered: player.speedRequested()
        }

        MMenuItem {
            objectName: "immersiveTiming"
            symbol: "settings"
            text: "Lyric timing"
            enabled: app.lyricLines.length > 0
            onTriggered: player.timingRequested()
        }

        MDivider {
        }

        MMenuItem {
            objectName: "immersiveMotionLyrics"
            text: "Lyrics over video"
            checkable: true
            checked: player.motionLyrics
            enabled: player.motionLayout
            onTriggered: player.motionLyricsRequested(!player.motionLyrics)
        }

        MMenuItem {
            objectName: "immersiveCoverflowToggle"
            text: "Up next covers"
            checkable: true
            checked: player.coverflow
            onTriggered: player.coverflowRequested(!player.coverflow)
        }

        MMenuItem {
            objectName: "immersiveAutoHide"
            text: "Auto-hide controls"
            checkable: true
            checked: player.autoHideControls || player.motionLayout
            enabled: !player.motionLayout
            onTriggered: player.autoHideRequested(!player.autoHideControls)
        }

    }

    Behavior on detailsOpacity {
        NumberAnimation {
            objectName: "immersiveDetailFadeMotion"
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

    NumberAnimation on opacity {
        from: 0
        to: 1
        duration: Theme.normal
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.effectsCurve
    }

}

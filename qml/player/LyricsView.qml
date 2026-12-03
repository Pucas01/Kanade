import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../library"
import "../material"

Item {
    id: lyricPane

    property bool searchOpen: false
    property var matches: []
    property string songId: app.current.id || ""
    readonly property int gapSeconds: {
        app.position;
        app.lyricLines;
        app.lyricOffset;
        return visible && following && !searchOpen && !app.lyricsBusy ? app.lyricGapSeconds : 0;
    }
    property bool expanded: false
    property var posterWidths: ({
    })
    readonly property var lyricSource: app.lyricLines
    property bool following: true
    property real readingY: -1
    property int textSize: app.lyricTextSize

    function openSearch() {
        searchOpen = true;
        refreshSearch();
        Qt.callLater(function() {
            if (lyricPane.searchOpen) {
                lyricSearch.forceActiveFocus();
                lyricSearch.selectAll();
            }
        });
    }

    function closeSearch() {
        searchOpen = false;
        following = true;
        resumeFollow.stop();
        lyricPane.forceActiveFocus();
        liveLyrics.centerCurrent();
    }

    function refreshSearch() {
        matches = app.searchLyrics(lyricSearch.text);
        lyricResults.currentIndex = matches.length ? 0 : -1;
    }

    function jumpMatch(index) {
        if (index < 0 || index >= matches.length || matches[index].start < 0)
            return ;

        app.seekLyric(matches[index].start);
        closeSearch();
    }

    function posterMeasure(word, pixelSize, letterSpacing, weight, width, round, slant) {
        const key = [word, pixelSize, letterSpacing, weight, width, round, slant].join("|");
        const known = posterWidths[key];
        if (known !== undefined)
            return known;

        posterProbe.text = "";
        posterProbe.font = Qt.font({
            "family": Theme.fontFamily,
            "pixelSize": pixelSize,
            "weight": weight,
            "letterSpacing": letterSpacing,
            "variableAxes": {
                "wdth": width,
                "ROND": round,
                "slnt": slant
            }
        });
        posterProbe.text = word;
        const measured = posterProbe.implicitWidth;
        posterWidths[key] = measured;
        return measured;
    }

    objectName: "lyricsView"
    onSongIdChanged: {
        lyricSearch.clear();
        matches = [];
        searchOpen = false;
    }
    onLyricSourceChanged: posterWidths = ({
    })
    onFollowingChanged: {
        if (following)
            liveLyrics.centerCurrent();

    }
    onExpandedChanged: liveLyrics.centerCurrent()
    onTextSizeChanged: liveLyrics.centerCurrent()

    Connections {
        function onLyricsChanged() {
            if (lyricPane.searchOpen)
                lyricPane.refreshSearch();

        }

        target: app
    }

    RowLayout {
        id: searchControls

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: visible ? 48 : 0
        visible: lyricPane.searchOpen
        spacing: 6

        MButton {
            objectName: "closeLyricSearch"
            symbol: "back"
            tip: "Back to lyrics"
            onClicked: lyricPane.closeSearch()
        }

        MSearchField {
            id: lyricSearch

            objectName: "lyricSearchField"
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            implicitHeight: 48
            placeholderText: "Find in lyrics"
            selectByMouse: true
            font.family: Theme.fontFamily
            font.pixelSize: Theme.bodyMedium
            color: Theme.text
            placeholderTextColor: Theme.muted
            Accessible.name: "Find in lyrics"
            onTextChanged: searchDelay.restart()
            Keys.onDownPressed: {
                lyricResults.currentIndex = Math.min(lyricPane.matches.length - 1, lyricResults.currentIndex + 1);
            }
            Keys.onUpPressed: {
                lyricResults.currentIndex = lyricPane.matches.length ? Math.max(0, lyricResults.currentIndex - 1) : -1;
            }
            Keys.onReturnPressed: {
                if (searchDelay.running) {
                    searchDelay.stop();
                    lyricPane.refreshSearch();
                } else if (lyricResults.currentIndex < 0) {
                    lyricPane.refreshSearch();
                }
                lyricPane.jumpMatch(lyricResults.currentIndex);
            }
            Keys.onEscapePressed: lyricPane.closeSearch()
        }

        KanadeText {
            text: lyricPane.matches.length
            visible: lyricSearch.text.length > 0
            color: Theme.muted
            font.pixelSize: Theme.labelMedium
            labelRole: true
        }

    }

    Timer {
        id: searchDelay

        interval: 90
        onTriggered: lyricPane.refreshSearch()
    }

    ListView {
        MSmoothWheel {}
        id: lyricResults

        objectName: "lyricSearchResults"
        anchors.fill: parent
        anchors.topMargin: searchControls.height + 8
        clip: true
        visible: lyricPane.searchOpen && lyricSearch.text.length > 0
        model: lyricPane.matches
        reuseItems: true
        spacing: 8
        currentIndex: -1
        highlightFollowsCurrentItem: false

        KanadeText {
            anchors.centerIn: parent
            visible: lyricPane.matches.length === 0
            text: "No matches"
            color: Theme.muted
        }

        highlight: Item {
            y: lyricResults.currentItem ? lyricResults.currentItem.y : 0

            Behavior on y {
                enabled: app.motion

                NumberAnimation {
                    objectName: "lyricSearchHighlightMotion"
                    duration: Theme.springFastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastSpatial
                }

            }

        }

        ScrollBar.vertical: MScrollBar {
        }

        delegate: AbstractButton {
            required property var modelData
            required property int index
            property bool pooled: false

            objectName: "lyricSearchResult_" + index
            visible: !pooled
            ListView.onPooled: pooled = true
            ListView.onReused: pooled = false
            width: lyricResults.width
            implicitHeight: matchText.implicitHeight + 24
            enabled: modelData.start >= 0
            Accessible.name: modelData.text
            Accessible.description: modelData.start >= 0 ? "Seek to " + app.formatTime(Math.max(0, modelData.start - app.lyricOffset)) : "Untimed lyric"
            onClicked: lyricPane.jumpMatch(index)

            KanadeText {
                font.features: {
                    "tnum": 1
                }
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: modelData.start >= 0
                text: app.formatTime(Math.max(0, modelData.start - app.lyricOffset))
                color: Theme.muted
                font.pixelSize: Theme.labelMedium
                labelRole: true
            }

            background: Rectangle {
                radius: Theme.shapeMedium
                color: parent.ListView.isCurrentItem ? Theme.high : Theme.clear(Theme.high)
            }

            contentItem: MatchText {
                id: matchText

                sourceText: modelData.text
                query: lyricSearch.text
                leftPadding: 12
                rightPadding: modelData.start >= 0 ? 64 : 12
                topPadding: 12
                bottomPadding: 12
                wrapMode: Text.Wrap
                font.pixelSize: Theme.bodyLarge
                color: Theme.text
            }

        }

    }

    KanadeText {
        id: gapCue

        objectName: "lyricGapCue"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        height: visible ? 36 : 0
        visible: lyricPane.gapSeconds > 0
        text: "Lyrics in " + lyricPane.gapSeconds + " s"
        color: Theme.muted
        font.pixelSize: Theme.labelLarge
        labelRole: true
        verticalAlignment: Text.AlignVCenter
        Accessible.name: text
    }

    Text {
        id: posterProbe

        visible: false
        textFormat: Text.PlainText
    }

    MLoadingIndicator {
        objectName: "lyricsSpinner"
        anchors.centerIn: parent
        running: app.lyricsBusy
        label: "Loading lyrics"
    }

    ListView {
        MSmoothWheel {}
        id: liveLyrics

        readonly property bool reading: lyricPane.readingY >= 0
        readonly property real readingCentre: lyricPane.readingY - y
        property int keyboardIndex: -1
        property Item timedLine: null
        readonly property real readingTop: readingCentre - (currentItem ? currentItem.height / 2 : 0)

        function showLine(index) {
            positionViewAtIndex(index, ListView.Center);
            if (reading)
                contentY += height / 2 - readingCentre;

        }

        function centerCurrent() {
            Qt.callLater(function() {
                if (lyricPane.following && liveLyrics.visible && app.lyricIndex >= 0)
                    liveLyrics.showLine(app.lyricIndex);

            });
        }

        function focusLine(index) {
            if (count < 1)
                return ;

            keyboardIndex = Math.max(0, Math.min(count - 1, index));
            following = false;
            resumeFollow.restart();
            showLine(keyboardIndex);
        }

        function seekKeyboardLine() {
            const line = keyboardIndex >= 0 ? app.lyricLines[keyboardIndex] : null;
            if (!line || line.start < 0)
                return ;

            app.seekLyric(line.start);
            following = true;
            resumeFollow.stop();
        }

        objectName: "liveLyrics"
        anchors.fill: parent
        anchors.topMargin: searchControls.height
        anchors.bottomMargin: gapCue.visible ? 44 : 0
        clip: true
        spacing: 12
        visible: !app.lyricsBusy && app.lyricLines.length > 0 && !(lyricPane.searchOpen && lyricSearch.text.length > 0)
        model: app.lyricLines
        reuseItems: true
        cacheBuffer: 100
        topMargin: height / 2
        bottomMargin: reading ? height - readingCentre : height / 2
        Component.onCompleted: centerCurrent()
        onCountChanged: centerCurrent()
        onVisibleChanged: {
            if (visible)
                centerCurrent();

        }
        onHeightChanged: centerCurrent()
        currentIndex: app.lyricIndex
        activeFocusOnTab: true
        keyNavigationEnabled: false
        Accessible.role: Accessible.List
        Accessible.name: {
            const index = keyboardIndex >= 0 ? keyboardIndex : currentIndex;
            const line = index >= 0 ? app.lyricLines[index] : null;
            return "Lyrics" + (line ? ", " + (line.text || "Instrumental") + ", " + (index + 1) + " of " + count : "");
        }
        onActiveFocusChanged: {
            if (activeFocus) {
                keyboardIndex = currentIndex >= 0 ? currentIndex : 0;
            }
        }
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Up) {
                focusLine(keyboardIndex - 1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Down) {
                focusLine(keyboardIndex + 1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Home) {
                focusLine(0);
                event.accepted = true;
            } else if (event.key === Qt.Key_End) {
                focusLine(count - 1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                seekKeyboardLine();
                event.accepted = true;
            }
        }
        preferredHighlightBegin: reading ? readingTop : height * 0.35
        preferredHighlightEnd: reading ? readingTop : height * 0.55
        highlightRangeMode: lyricPane.following ? ListView.ApplyRange : ListView.NoHighlightRange
        highlightFollowsCurrentItem: false
        boundsBehavior: Flickable.StopAtBounds
        onMovementStarted: {
            lyricPane.following = false;
            resumeFollow.restart();
        }

        MTooltip {
            objectName: "lyricLineTime"
            parent: liveLyrics.timedLine || liveLyrics
            visible: !!liveLyrics.timedLine
            delay: 700
            text: liveLyrics.timedLine ? app.formatTime(Math.max(0, liveLyrics.timedLine.modelData.start - app.lyricOffset)) : ""
        }

        highlight: Item {
            y: liveLyrics.currentItem ? liveLyrics.currentItem.y : 0

            Behavior on y {
                enabled: app.motion

                NumberAnimation {
                    objectName: "lyricHighlightMotion"
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

            }

        }

        ScrollBar.vertical: MScrollBar {
            opacity: lyricPane.expanded && !hovered && !pressed ? 0 : 1
        }

        delegate: Item {
            id: lyricLine

            required property var modelData
            required property int index
            property bool current: index === app.lyricIndex
            property bool completedHidden: !app.keepCompletedLyrics && (modelData.end > 0 ? app.position + app.lyricOffset >= modelData.end : app.lyricIndex > index)
            readonly property bool hovered: lineHover.hovered
            readonly property real edgeTop: y - liveLyrics.contentY
            readonly property real edgeBand: Math.max(1, lyricLabel.lineHeight)
            readonly property real edgeOpacity: current ? 1 : Math.max(0, Math.min(1, Math.min(edgeTop, liveLyrics.height - edgeTop - height) / edgeBand))
            readonly property bool showsTime: modelData.start >= 0 && (hovered || (liveLyrics.activeFocus && liveLyrics.keyboardIndex === index))
            property bool posterHeld: false
            readonly property bool hasLetters: /[^\s.,;:!?'"()\[\]\-–—…*~_♪♫]/.test(modelData.text || "")

            objectName: "lyricLine"
            width: liveLyrics.width
            implicitHeight: (posterLoader.item ? posterLoader.item.implicitHeight + lyricLabel.topPadding + lyricLabel.bottomPadding : lyricLabel.implicitHeight) + 20
            opacity: completedHidden ? 0 : edgeOpacity
            enabled: !completedHidden
            activeFocusOnTab: false
            Accessible.role: Accessible.ListItem
            Accessible.ignored: completedHidden
            Accessible.name: modelData.text || "Instrumental"
            onShowsTimeChanged: {
                if (showsTime)
                    liveLyrics.timedLine = lyricLine;
                else if (liveLyrics.timedLine === lyricLine)
                    liveLyrics.timedLine = null;
            }
            onCurrentChanged: {
                if (current) {
                    posterHeld = true;
                }
            }
            Component.onCompleted: posterHeld = current
            ListView.onReused: posterHeld = current

            HoverHandler {
                id: lineHover
            }

            TapHandler {
                onTapped: {
                    app.seekLyric(lyricLine.modelData.start);
                    lyricPane.following = true;
                    resumeFollow.stop();
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: Theme.shapeMedium
                color: lyricLine.hovered ? Theme.high : Theme.clear(Theme.high)

                MFocusRing {
                    inward: true
                    targetRadius: Theme.shapeMedium
                    visible: liveLyrics.activeFocus && liveLyrics.keyboardIndex === lyricLine.index
                }

            }

            KanadeText {
                id: lyricLabel

                objectName: "lyricLabel"
                anchors.fill: parent
                text: lyricLine.modelData.text || "…"
                leftPadding: 8
                rightPadding: 8
                topPadding: 10
                bottomPadding: 10
                scaled: true
                font.pixelSize: lyricPane.expanded ? Math.max(24, Math.min(app.lyricTextSize * 1.68, width / 14 * app.lyricTextSize / 25)) : app.lyricTextSize
                font.weight: Font.Medium
                wrapMode: Text.Wrap
                elide: Text.ElideNone
                lineSpacing: 1.25
                color: lyricLine.current || (liveLyrics.activeFocus && liveLyrics.keyboardIndex === index) ? Theme.primary : Theme.muted
                scale: lyricLine.current ? 1 : 0.86
                transformOrigin: Item.Left
                opacity: posterLoader.item ? 0 : 1

                Behavior on scale {
                    id: lyricScaleBehavior

                    enabled: app.motion

                    NumberAnimation {
                        objectName: "lyricScaleMotion"
                        duration: Theme.springSpatialMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springSpatial
                    }

                }

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.normal
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.effectsCurve
                    }

                }

            }

            Loader {
                id: posterLoader

                anchors.left: lyricLabel.left
                anchors.leftMargin: lyricLabel.leftPadding
                anchors.verticalCenter: lyricLabel.verticalCenter
                anchors.verticalCenterOffset: (lyricLabel.topPadding - lyricLabel.bottomPadding) / 2
                active: app.posterLyrics && lyricLine.hasLetters && (lyricLine.current || lyricLine.posterHeld)

                transform: Scale {
                    origin.x: -lyricLabel.leftPadding
                    origin.y: posterLoader.height / 2 - posterLoader.anchors.verticalCenterOffset
                    xScale: lyricLabel.scale
                    yScale: lyricLabel.scale
                }

                sourceComponent: PosterLine {
                    width: lyricLabel.width - lyricLabel.leftPadding - lyricLabel.rightPadding
                    text: lyricLine.modelData.text || ""
                    pixelSize: lyricLabel.font.pixelSize
                    rowHeight: lyricLabel.lineHeight
                    restHeight: lyricLabel.implicitHeight - lyricLabel.topPadding - lyricLabel.bottomPadding
                    letterSpacing: lyricLabel.font.letterSpacing
                    restColor: lyricLabel.color
                    measureWord: lyricPane.posterMeasure
                    shown: lyricLine.current
                    onRestored: lyricLine.posterHeld = false
                }

            }

            Behavior on opacity {
                enabled: app.motion && lyricLine.edgeOpacity >= 1

                NumberAnimation {
                    duration: Theme.springEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springEffects
                }

            }

        }

    }

    Timer {
        id: resumeFollow

        interval: 8000
        onTriggered: lyricPane.following = true
    }

    MButton {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Follow lyrics"
        filled: true
        visible: liveLyrics.visible && !lyricPane.following
        onClicked: {
            lyricPane.following = true;
            resumeFollow.stop();
        }
    }

    ScrollView {
        MSmoothWheel {}
        id: lyricsScroll

        anchors.fill: parent
        anchors.topMargin: searchControls.height
        visible: !app.lyricsBusy && app.lyricLines.length === 0 && !(lyricPane.searchOpen && lyricSearch.text.length > 0)
        contentWidth: availableWidth
        clip: true

        KanadeText {
            width: lyricsScroll.availableWidth
            text: app.lyrics || "Lyrics unavailable"
            scaled: true
            wrapMode: Text.Wrap
            elide: Text.ElideNone
            font.pixelSize: lyricPane.expanded ? app.lyricTextSize * 1.12 : app.lyricTextSize * 0.84
            lineSpacing: 1.55
            color: app.lyrics ? Theme.text : Theme.muted
        }

    }

    MButton {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        text: "Try again"
        tonal: true
        visible: !app.lyrics && !app.lyricsBusy && !lyricPane.searchOpen && app.currentIndex >= 0
        onClicked: app.reloadLyrics()
    }

}

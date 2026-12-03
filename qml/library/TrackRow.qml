import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"
import "../player"

ItemDelegate {
    id: row

    property var track: ({
    })
    property int rowIndex: -1
    property var selection: null
    property int selectionIndex: -1
    property var listOwner: null
    property var dragHub: null
    property bool selected: selection ? (selection.revision, selection.contains(selectionIndex)) : false
    property bool selectable: selection && !!(track.videoId || track.localPath || track.spotifyUri) && track.available !== false
    property bool keyboardCurrent: activeFocus || (listOwner && listOwner.activeFocus && listOwner.currentIndex === selectionIndex)
    property bool tooltipFocusFromPointer: false
    property bool selectionVisible: selectable && (hovered || pointer.containsMouse || keyboardCurrent || selection.count > 0)
    property bool motionRaised: false
    property string matchQuery: ""
    readonly property bool titleRevealAllowed: !dragging && (!dragHub || !dragHub.owner) && (!listOwner || (!listOwner.moving && y >= listOwner.contentY && y + height <= listOwner.contentY + listOwner.height))
    property bool dragging: false
    readonly property bool carried: dragging
    readonly property color titleInk: carried ? Theme.containerText : selected ? Theme.secondaryContainerText : active ? Theme.primary : Theme.text
    readonly property color supportInk: carried ? Theme.containerText : selected ? Theme.secondaryContainerText : Theme.muted
    readonly property color actionInk: carried ? Theme.containerText : selected ? Theme.secondaryContainerText : Theme.muted
    property point pressPoint
    property int pressModifiers: 0
    property bool queueMode: false
    property bool albumMode: false
    property string albumArtist: ""
    readonly property bool repeatedAlbumArtist: albumMode && String(track.artist || "").trim().toLocaleLowerCase() === albumArtist.trim().toLocaleLowerCase()
    property bool segmented: false
    property bool firstInRun: true
    property bool lastInRun: true
    readonly property bool pointerOver: pointer.containsMouse
    property real swipe: 0
    property bool swiping: false
    readonly property real dismissThreshold: width / 3
    property bool active: queueMode ? rowIndex === app.currentIndex : app.current.id !== undefined && app.current.id === track.id
    property bool pooled: false
    readonly property int leadingSize: queueMode ? (app.compactDensity ? 40 : 56) : Theme.rowArtwork

    signal dismissRequested()
    signal menuRequested(var item, int index, var anchor)
    property var contextPoint: null

    function pointerInside(item) {
        const p = item.mapFromItem(pointer, pointer.mouseX, pointer.mouseY);
        return pointer.containsMouse && p.x >= 0 && p.x < item.width && p.y >= 0 && p.y < item.height;
    }

    function firstTabStop() {
        return actionsButton.visible ? actionsButton : null;
    }

    function lastTabStop() {
        return firstTabStop();
    }

    function stepTab(forward) {
        return !!listOwner && !!listOwner.tabFrom && listOwner.tabFrom(selectionIndex, false, forward);
    }

    onKeyboardCurrentChanged: {
        if (!keyboardCurrent) {
            tooltipFocusFromPointer = false;
        }
    }
    z: motionRaised && app.motion ? 2 : 0
    ListView.onPooled: pooled = true
    ListView.onReused: {
        pooled = false;
        motionRaised = false;
        tooltipFocusFromPointer = false;
        opacity = Qt.binding(() => {
            return enabled ? 1 : Theme.disabledContentOpacity;
        });
    }
    topPadding: 8
    bottomPadding: 8
    leftPadding: 16
    rightPadding: 16
    implicitHeight: Math.max(queueMode ? (app.compactDensity ? 56 : 72) : repeatedAlbumArtist ? 56 : Theme.rowHeight, leadingSize + topPadding + bottomPadding)
    width: ListView.view ? ListView.view.width : 500
    hoverEnabled: true
    enabled: track.available !== false
    opacity: enabled ? 1 : Theme.disabledContentOpacity
    Accessible.description: selectable ? "Ctrl-click to toggle selection, Shift-click for a range. Drag selected songs to move them." : ""
    Accessible.name: (track.title || "") + ", " + (track.artist || "")
    Accessible.selected: selected

    Connections {
        function onSettingsChanged() {
            if (!app.motion)
                rowResize.complete();

        }

        target: app
    }

    Item {
        readonly property bool committing: Math.abs(row.swipe) >= row.dismissThreshold

        objectName: "swipeReveal"
        anchors.fill: parent
        z: -0.5
        visible: row.swipe !== 0

        Rectangle {
            anchors.fill: parent
            radius: Theme.listActive
            color: Theme.surface
        }

        Rectangle {
            objectName: "swipeAction"
            anchors.verticalCenter: parent.verticalCenter
            x: row.swipe > 0 ? 16 : parent.width - width - 16
            width: 40
            height: 40
            radius: parent.committing ? Theme.listActive : Theme.shapeFull(height)
            color: parent.committing ? Theme.primary : Theme.secondaryContainer

            Icon {
                anchors.centerIn: parent
                name: "remove"
                size: 20
                ink: parent.parent.committing ? Theme.primaryText : Theme.secondaryContainerText
            }

            Behavior on radius {
                enabled: app.motion

                NumberAnimation {
                    duration: Theme.springFastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastSpatial
                }

            }

            Behavior on color {
                ColorAnimation {
                    duration: Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

    }

    NumberAnimation {
        id: swipeReturn

        target: row
        property: "swipe"
        to: 0
        duration: Theme.springFastSpatialMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.springFastSpatial
    }

    MouseArea {
        id: pointer

        anchors.fill: parent
        anchors.rightMargin: 60
        enabled: !!row.selection
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true
        preventStealing: true
        onPressed: (mouse) => {
            titleLabel.dismissTooltip();
            supportLabel.dismissTooltip();
            if (mouse.button === Qt.RightButton) {
                if (row.track.kind !== "smart") {
                    row.contextPoint = pointer.mapToItem(row, mouse.x, mouse.y);
                    row.menuRequested(row.track, row.rowIndex, row);
                }

                return ;
            }
            row.tooltipFocusFromPointer = true;
            row.pressPoint = Qt.point(mouse.x, mouse.y);
            row.pressModifiers = mouse.modifiers;
            row.dragging = false;
            row.forceActiveFocus();
            row.listOwner.currentIndex = row.selectionIndex;
        }
        onPositionChanged: (mouse) => {
            if (!(pressedButtons & Qt.LeftButton) || !row.selectable)
                return ;

            const dx = mouse.x - row.pressPoint.x, dy = mouse.y - row.pressPoint.y;
            if (row.queueMode && !row.dragging && !row.swiping && Math.abs(dx) > 10 && Math.abs(dx) > Math.abs(dy) * 1.5) {
                swipeReturn.stop();
                row.swiping = true;
            }
            if (row.swiping) {
                row.swipe = dx;
                return ;
            }
            const p = mapToItem(null, mouse.x, mouse.y);
            if (!row.dragging && Math.hypot(dx, dy) > 10) {
                row.dragging = true;
                row.listOwner.beginDrag(row.selectionIndex, p);
            }
            if (row.dragging)
                row.dragHub.move(p);

        }
        onReleased: (mouse) => {
            if (mouse.button === Qt.RightButton)
                return ;

            if (row.swiping) {
                row.swiping = false;
                if (Math.abs(row.swipe) > row.dismissThreshold)
                    row.dismissRequested();

                swipeReturn.restart();
                return ;
            }
            if (row.dragging) {
                row.dragHub.finish();
                row.dragging = false;
                return ;
            }
            if (row.selectable && (mouse.x < 64 || row.pressModifiers & (Qt.ControlModifier | Qt.ShiftModifier)))
                row.selection.select(row.selectionIndex, mouse.x < 64 ? Qt.ControlModifier : row.pressModifiers);
            else if (row.selection.count && row.selectable)
                row.selection.select(row.selectionIndex, 0);
            else
                row.clicked();
        }
        onCanceled: {
            if (row.dragging)
                row.dragHub.cancel();

            row.dragging = false;
            if (row.swiping) {
                row.swiping = false;
                swipeReturn.restart();
            }
        }
        onDoubleClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton && !(mouse.modifiers & (Qt.ControlModifier | Qt.ShiftModifier)))
                row.clicked();

        }
    }

    Behavior on implicitHeight {
        enabled: app.motion && visible && !dragging

        NumberAnimation {
            id: rowResize

            objectName: "trackRowResizeMotion"
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

    background: Rectangle {
        id: rowContainer

        readonly property int stateCorner: row.dragging || row.motionRaised || row.down || row.keyboardCurrent ? Theme.listActive : row.selected || row.active ? Theme.listActive : row.hovered || row.pointerOver ? Theme.listHovered : Theme.listRest
        readonly property bool wholeShape: !row.segmented || stateCorner !== Theme.listRest

        y: row.segmented ? Theme.listSegmentedGap / 2 : 0
        height: row.height - (row.segmented ? Theme.listSegmentedGap : 0)
        topLeftRadius: wholeShape ? stateCorner : row.firstInRun ? Theme.listActive : Theme.listRest
        topRightRadius: topLeftRadius
        bottomLeftRadius: wholeShape ? stateCorner : row.lastInRun ? Theme.listActive : Theme.listRest
        bottomRightRadius: bottomLeftRadius
        color: row.carried ? Theme.primaryContainer : row.selected ? Theme.secondaryContainer : row.motionRaised ? Theme.container : row.active ? Theme.high : row.hovered ? Theme.container : row.segmented ? Theme.container : Theme.clear(Theme.container)
        border.width: row.keyboardCurrent ? Theme.focusRingWidth : 0
        border.color: Theme.focusRing

        MElevation {
            anchors.fill: parent
            radius: parent.topLeftRadius
            level: row.motionRaised || row.dragging ? 4 : 0
        }

        Rectangle {
            objectName: "rowDraggedLayer"
            anchors.fill: parent
            radius: parent.radius
            color: Theme.text
            opacity: row.motionRaised ? Theme.draggedOpacity : 0
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        transform: Translate {
            x: row.swipe
        }

        Behavior on color {
            ColorAnimation {
                duration: Theme.springEffectsMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springEffects
            }

        }

        Behavior on topLeftRadius {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

        Behavior on bottomLeftRadius {
            enabled: app.motion

            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

    }

    contentItem: RowLayout {
        spacing: 12

        Item {
            objectName: "trackLeading"
            Layout.preferredWidth: row.leadingSize
            Layout.preferredHeight: row.leadingSize

            Icon {
                objectName: "mixKindIcon"
                anchors.centerIn: parent
                name: "filter"
                size: 24
                ink: Theme.primary
                visible: row.track.kind === "smart"
            }

            Artwork {
                objectName: "trackLeadingArtwork"
                visible: row.track.kind !== "smart"
                anchors.fill: parent
                url: row.track.art || ""
                radius: Theme.shapeSmall
                pixels: 112
            }

            MCheckbox {
                objectName: "rowCheckbox"
                anchors.centerIn: parent
                visible: opacity > 0
                opacity: row.selectionVisible ? 1 : 0
                checked: row.selected
                enabled: false
                presentational: true
                Accessible.ignored: true

                Behavior on opacity {
                    NumberAnimation {
                        duration: app.motion ? Theme.fast : 0
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.fastEffectsCurve
                    }

                }

            }

        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            MatchText {
                id: titleLabel

                objectName: "trackTitle"
                query: row.matchQuery
                tooltipEnabled: row.titleRevealAllowed
                revealFocused: row.keyboardCurrent && !row.tooltipFocusFromPointer
                pointerHovered: row.pointerInside(titleLabel)
                sourceText: row.track.title || ""
                Layout.fillWidth: true
                font.pixelSize: Theme.bodyLarge
                typeRole: "bodyLarge"
                color: row.titleInk
            }

            MatchText {
                id: supportLabel

                objectName: "trackSupport"
                visible: row.track.kind === "smart" || !row.repeatedAlbumArtist
                query: row.matchQuery
                tooltipEnabled: row.titleRevealAllowed
                revealFocused: row.keyboardCurrent && !row.tooltipFocusFromPointer
                pointerHovered: row.pointerInside(supportLabel)
                sourceText: row.track.kind === "smart" ? (row.track.description || "") : row.track.artist || (row.track.kind === "artist" ? "Artist" : row.track.kind === "album" ? "Album" : row.track.kind === "playlist" ? "Playlist" : "")
                Layout.fillWidth: true
                color: row.supportInk
                font.pixelSize: Theme.bodyMedium
                typeRole: "bodyMedium"
            }

        }

        Loader {
            objectName: "trailingIndicatorLoader"
            active: row.active
            visible: active

            sourceComponent: PlayingIndicator {
                ink: row.titleInk
            }

        }

        KanadeText {
            font.features: {
                "tnum": 1
            }
            visible: !row.queueMode || row.width > 350
            text: row.track.duration || (row.track.seconds ? app.formatTime(row.track.seconds * 1000) : "")
            font.pixelSize: Theme.labelSmall
            labelRole: true
            color: row.supportInk
            Layout.rightMargin: 2
        }

        MButton {
            id: actionsButton

            Keys.onTabPressed: (event) => {
                return event.accepted = row.stepTab(!(event.modifiers & Qt.ShiftModifier));
            }
            Keys.onBacktabPressed: (event) => {
                return event.accepted = row.stepTab(false);
            }
            visible: row.track.kind !== "smart"
            symbol: "more"
            tip: "Track actions"
            Accessible.name: "Actions for " + (row.track.title || "track")
            ink: row.actionInk
            onClicked: row.menuRequested(row.track, row.rowIndex, this)
        }

        transform: Translate {
            x: row.swipe
        }

    }

}

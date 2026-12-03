import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Sung.Native 1.0
import "../material"

ListView {
    id: list

    property bool queueMode: false
    readonly property bool albumRows: !queueMode && !!app.albumInfo.summary
    readonly property string albumArtist: albumRows ? (app.albumInfo.artist || "") : ""
    property bool segmented: queueMode
    property bool groupFolders: false
    property bool groupDiscs: false
    property bool groupReady: false
    property var folded: ({
    })
    property var groupRows: ({
    })
    readonly property bool foldable: !queueMode && (groupFolders || groupDiscs)
    property bool steppingTab: false
    property var focusBefore: null
    property string typeAhead: ""
    property int typeAheadRow: -1
    property bool reorderEnabled: false
    property string playlistId: ""
    property string matchQuery: ""
    readonly property int dropIndex: drop.containsDrag ? drop.before : -1
    readonly property int dropParting: 10
    required property var dragHub
    property alias selection: selection
    readonly property bool animateEdits: queueMode && app.motion && visible && Window.window && Window.window.visible && Window.window.visibility !== Window.Minimized

    signal activate(int row, var item)
    signal menuRequested(var item, int row, var anchor)
    signal removeSelected()
    signal addSelected()

    function scheduleGroups() {
        if (groupReady)
            groupRefresh.restart();

    }

    function groupKey(item) {
        return groupFolders ? String(item.localPath || "").slice(0, String(item.localPath || "").lastIndexOf("/")) : "Disc " + Math.max(1, item.discNumber || 1);
    }

    function rebuildGroups() {
        const groups = {
        };
        if (foldable && model) {
            for (let i = 0; i < model.count; ++i) {
            const key = groupKey(model.get(i));
            if (!groups[key])
                groups[key] = [];

            groups[key].push(i);
        };
        }
        groupRows = groups;
        updateExcluded();
    }

    function updateExcluded() {
        let rows = [];
        if (foldable) {
            for (const key of Object.keys(folded)) if (folded[key] && groupRows[key]) {
            rows = rows.concat(groupRows[key]);
        } ;
        }
        selection.excludedRows = rows;
        if (currentIndex >= 0 && rowFolded(currentIndex))
            currentIndex = -1;

    }

    function rowFolded(row) {
        return foldable && model && !!folded[groupKey(model.get(row))];
    }

    function toggleGroup(key) {
        const state = Object.assign({
        }, folded);
        state[key] = !state[key];
        folded = state;
        updateExcluded();
    }

    function groupStart(row) {
        return !foldable || row === 0 || groupKey(model.get(row - 1)) !== groupKey(model.get(row));
    }

    function headingFor(key) {
        for (const child of contentItem.children) if (child.visible && child.section === key && child.objectName.endsWith("Heading")) {
            return child;
        }
        return null;
    }

    function inUnit(item) {
        for (let part = item; part && part !== list; part = part.parent) if (part.parent === contentItem) {
            return part.selectionIndex !== undefined || part.objectName.endsWith("Heading");
        }
        return false;
    }

    function focusUnit(row, heading, forward) {
        positionViewAtIndex(row, ListView.Contain);
        const unit = heading ? headingFor(groupKey(model.get(row))) : itemAtIndex(row);
        const stop = unit ? (forward ? unit.firstTabStop() : unit.lastTabStop()) : null;
        if (!stop)
            return false;

        steppingTab = true;
        stop.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
        steppingTab = false;
        return true;
    }

    function leave(forward) {
        let item = Window.window ? Window.window.activeFocusItem : null;
        for (let step = 0; item && step < 400; ++step) {
            item = item.nextItemInFocusChain(forward);
            if (item && !inUnit(item)) {
                steppingTab = true;
                item.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                steppingTab = false;
                return true;
            }
        }
        return false;
    }

    function nextUnit(row, heading, forward) {
        if (forward) {
            if (heading && !rowFolded(row))
                return {
                "row": row,
                "heading": false
            };

            let next = row + 1;
            if (heading)
                while (next < count && !groupStart(next))++next;

            return next < count ? {
                "row": next,
                "heading": foldable && groupStart(next)
            } : null;
        }
        if (!heading && foldable && groupStart(row))
            return {
            "row": row,
            "heading": true
        };

        const previous = row - 1;
        if (previous < 0)
            return null;

        if (rowFolded(previous))
            return {
            "row": groupRows[groupKey(model.get(previous))][0],
            "heading": true
        };

        return {
            "row": previous,
            "heading": false
        };
    }

    function stepUnits(row, heading, forward) {
        let unit = {
            "row": row,
            "heading": heading
        };
        for (let step = 0; step <= count; ++step) {
            unit = nextUnit(unit.row, unit.heading, forward);
            if (!unit)
                return false;

            if (focusUnit(unit.row, unit.heading, forward))
                return true;

        }
        return false;
    }

    function tabFrom(row, heading, forward) {
        return stepUnits(row, heading, forward) || leave(forward);
    }

    function stepFrom(item, forward) {
        for (let part = item; part && part !== list; part = part.parent) {
            if (part.parent !== contentItem)
                continue;

            if (part.selectionIndex !== undefined)
                return stepUnits(part.selectionIndex, false, forward);

            if (!part.objectName.endsWith("Heading") || part.firstRow < 0)
                return false;

            const within = forward ? part.lastTabStop() : part.firstTabStop();
            if (within && item !== within && (forward ? item === part.firstTabStop() : item === part.lastTabStop())) {
                within.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                return true;
            }
            return stepUnits(part.firstRow, true, forward);
        }
        return false;
    }

    function enter(forward) {
        if (count < 1)
            return false;

        if (forward)
            return focusUnit(0, foldable, true) || tabFrom(0, foldable, true);

        const last = count - 1;
        if (rowFolded(last)) {
            const start = groupRows[groupKey(model.get(last))][0];
            return focusUnit(start, true, false) || tabFrom(start, true, false);
        }
        return focusUnit(last, false, false) || tabFrom(last, false, false);
    }

    function matchRow(prefix) {
        if (!prefix || !model)
            return -1;

        let artistRow = -1;
        for (let i = 0; i < model.count; ++i) {
            if (rowFolded(i))
                continue;

            const row = model.get(i);
            if (String(row.title || "").toLowerCase().startsWith(prefix))
                return i;

            if (artistRow < 0 && String(row.artist || "").toLowerCase().startsWith(prefix))
                artistRow = i;

        }
        return artistRow;
    }

    function typeAheadKey(event) {
        if (!app.typeAheadJump || event.text.length !== 1)
            return false;

        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return false;

        const character = event.text.toLowerCase();
        if (character < " " || (character === " " && !list.typeAhead))
            return false;

        const candidate = list.typeAhead + character;
        const row = matchRow(candidate);
        typeAheadIdle.restart();
        if (row < 0)
            return true;

        list.typeAhead = candidate;
        list.typeAheadRow = row;
        currentIndex = row;
        positionViewAtIndex(row, ListView.Contain);
        forceActiveFocus();
        return true;
    }

    function sourceRows() {
        return selection.rows.map((i) => {
            return list.queueMode ? i : app.collection.sourceIndex(i);
        });
    }

    function beginDrag(row, point) {
        if (!selection.contains(row))
            selection.select(row, 0);

        list.dragHub.begin(list, sourceRows(), selection.items(), point);
    }

    function insertion(y) {
        const row = indexAt(1, contentY + y);
        if (row < 0) {
            const at = y + contentY;
            let next = count;
            for (let i = 0; i < contentItem.children.length; ++i) {
                const child = contentItem.children[i];
                if (child.selectionIndex !== undefined && child.y >= at)
                    next = Math.min(next, child.selectionIndex);

            }
            return at <= originY ? 0 : next;
        }
        const item = itemAtIndex(row);
        return row + (item && contentY + y > item.y + item.height / 2 ? 1 : 0);
    }

    onGroupFoldersChanged: {
        folded = {
        };
        scheduleGroups();
    }
    onGroupDiscsChanged: {
        folded = {
        };
        scheduleGroups();
    }
    onModelChanged: {
        folded = {
        };
        scheduleGroups();
    }
    Component.onCompleted: {
        groupReady = true;
        rebuildGroups();
    }
    clip: true
    spacing: segmented ? 0 : foldable ? 0 : 4
    reuseItems: true
    cacheBuffer: 80
    boundsBehavior: Flickable.StopAtBounds
    onAnimateEditsChanged: {
        if (!animateEdits) {
            for (const child of contentItem.children) if (child.motionRaised !== undefined) {
                child.motionRaised = false;
            }
        }
    }
    section.property: queueMode ? "queueOrigin" : groupFolders ? "musicFolder" : groupDiscs ? "musicDisc" : ""
    section.criteria: ViewSection.FullString
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_A && (event.modifiers & Qt.ControlModifier)) {
            selection.selectAll();
            event.accepted = true;
        } else if (event.key === Qt.Key_Escape && selection.count) {
            selection.clear();
            event.accepted = true;
        } else if (event.key === Qt.Key_Delete && selection.count) {
            list.removeSelected();
            event.accepted = true;
        } else if ([Qt.Key_Up, Qt.Key_Down, Qt.Key_Home, Qt.Key_End, Qt.Key_PageUp, Qt.Key_PageDown].indexOf(event.key) >= 0) {
            const previous = currentIndex;
            const page = Math.max(1, Math.floor(height / ((currentItem ? currentItem.height : 72) + spacing)));
            let next = currentIndex + (event.key === Qt.Key_Down ? 1 : event.key === Qt.Key_Up ? -1 : event.key === Qt.Key_PageDown ? page : -page);
            if (event.key === Qt.Key_Home)
                next = 0;
            else if (event.key === Qt.Key_End)
                next = count - 1;
            next = Math.max(0, Math.min(count - 1, next));
            const step = (event.key === Qt.Key_Up || event.key === Qt.Key_PageUp || event.key === Qt.Key_End) ? -1 : 1;
            while (next >= 0 && next < count && rowFolded(next))next += step
            currentIndex = next >= 0 && next < count ? next : -1;
            if (currentIndex >= 0)
                positionViewAtIndex(currentIndex, ListView.Contain);

            if ((event.modifiers & Qt.ShiftModifier) && !selection.count && previous >= 0)
                selection.select(previous, 0);

            if (event.modifiers & Qt.ShiftModifier)
                selection.select(currentIndex, event.modifiers);

            forceActiveFocus();
            event.accepted = true;
        } else if ((event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier))) && currentIndex >= 0 && currentItem) {
            const item = model.get(currentIndex);
            if (item.kind !== "smart")
                list.menuRequested(item, list.queueMode ? currentIndex : app.collection.sourceIndex(currentIndex), currentItem);

            event.accepted = true;
        } else if ((event.key === Qt.Key_Space) && (event.modifiers & Qt.ControlModifier)) {
            selection.select(currentIndex, Qt.ControlModifier);
            event.accepted = true;
        } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && currentIndex >= 0) {
            list.activate(currentIndex, model.get(currentIndex));
            event.accepted = true;
        } else if (list.typeAheadKey(event)) {
            event.accepted = true;
        }
    }

    Timer {
        id: groupRefresh

        interval: 0
        onTriggered: list.rebuildGroups()
    }

    Connections {
        function onActiveFocusItemChanged() {
            const item = list.Window.window.activeFocusItem;
            const before = list.focusBefore;
            list.focusBefore = item;
            if (!item || list.steppingTab || !list.inUnit(item) || (before && list.inUnit(before)))
                return ;

            if (item.focusReason === Qt.TabFocusReason)
                list.enter(true);
            else if (item.focusReason === Qt.BacktabFocusReason)
                list.enter(false);
        }

        target: list.Window.window
    }

    Timer {
        id: typeAheadIdle

        interval: 900
        onTriggered: list.typeAhead = ""
    }

    RowSelection {
        id: selection

        model: list.model
    }

    Connections {
        function cancelDrag() {
            if (list.dragHub.owner === list)
                list.dragHub.cancel();

        }

        function onModelReset() {
            cancelDrag();
            list.folded = {
            };
            list.scheduleGroups();
        }

        function onRowsInserted() {
            cancelDrag();
            list.scheduleGroups();
        }

        function onRowsRemoved() {
            cancelDrag();
            list.scheduleGroups();
        }

        function onRowsMoved() {
            cancelDrag();
            list.scheduleGroups();
        }

        function onLayoutChanged() {
            cancelDrag();
            list.scheduleGroups();
        }

        target: list.model
    }

    MSmoothWheel {
        flick: list
    }

    DropArea {
        id: drop

        property int before: -1
        property real pointerY: 0

        function compatible() {
            return list.queueMode || (list.reorderEnabled && list.dragHub.owner === list);
        }

        objectName: "trackDropArea"
        parent: list
        anchors.fill: parent
        keys: ["sung-tracks"]
        onEntered: (drag) => {
            drag.accepted = compatible();
            if (drag.accepted) {
                pointerY = drag.y;
                before = list.insertion(drag.y);
            }
        }
        onPositionChanged: (drag) => {
            pointerY = drag.y;
            before = list.insertion(drag.y);
        }
        onExited: before = -1
        onDropped: (event) => {
            if (!compatible())
                return ;

            const at = list.insertion(event.y);
            const hub = list.dragHub;
            if (hub.owner === list) {
                if (list.queueMode)
                    app.moveQueueRows(hub.rows, at);
                else if (app.serverPlaylistEditable)
                    app.moveServerRows(hub.rows, at);
                else
                    app.movePlaylistRows(list.playlistId, hub.rows, at);
            } else if (list.queueMode) {
                app.enqueueItems(hub.items, false, at);
            }
            event.acceptProposedAction();
            before = -1;
        }

        Timer {
            interval: 30
            repeat: true
            running: drop.containsDrag && (drop.pointerY < 36 || drop.pointerY > list.height - 36)
            onTriggered: {
                list.contentY = Math.max(list.originY, Math.min(Math.max(list.originY, list.contentHeight - list.height + list.originY), list.contentY + (drop.pointerY < 36 ? -12 : 12)));
                drop.before = list.insertion(drop.pointerY);
            }
        }

    }

    Rectangle {
        parent: list
        anchors.fill: parent
        z: 9
        radius: Theme.shapeLarge
        color: "transparent"
        border.color: Theme.focusRing
        border.width: 2
        visible: drop.containsDrag
    }

    Rectangle {
        objectName: "dropZone"
        parent: list
        z: 10
        width: list.width
        height: 2 * list.dropParting
        radius: Theme.listActive
        color: Theme.surfaceLow
        visible: drop.containsDrag && drop.before >= 0
        y: {
            const item = list.itemAtIndex(drop.before);
            return Math.max(0, Math.min(list.height - height, (item ? item.y - list.contentY : list.contentHeight - list.contentY) - list.dropParting));
        }
    }

    displaced: Transition {
        enabled: list.animateEdits && app.motion

        NumberAnimation {
            objectName: "trackDisplaceMotion"
            properties: "x,y"
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

    move: Transition {
        enabled: list.animateEdits

        SequentialAnimation {
            PropertyAction {
                property: "motionRaised"
                value: true
            }

            NumberAnimation {
                objectName: "trackMoveMotion"
                properties: "x,y"
                duration: Theme.springSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springSpatial
            }

            PropertyAction {
                property: "motionRaised"
                value: false
            }

        }

    }

    add: Transition {
        enabled: list.animateEdits && app.motion

        NumberAnimation {
            objectName: "trackAddMotion"
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.springEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springEffects
        }

    }

    remove: Transition {
        enabled: list.animateEdits && app.motion

        NumberAnimation {
            objectName: "trackRemoveMotion"
            property: "opacity"
            to: 0
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

    section.delegate: Item {
        id: heading

        required property string section
        readonly property int firstRow: (list.groupRows[heading.section] || [-1])[0]

        function firstTabStop() {
            return groupToggle.visible ? groupToggle : null;
        }

        function lastTabStop() {
            return groupPlay.visible ? groupPlay : null;
        }

        objectName: list.groupFolders ? "folderHeading" : "sourceHeading"
        width: list.width
        height: list.foldable ? 48 : 32

        RowLayout {
            anchors.fill: parent
            spacing: 4

            MButton {
                id: groupToggle

                Keys.onBacktabPressed: (event) => {
                    return event.accepted = heading.firstRow >= 0 && list.tabFrom(heading.firstRow, true, false);
                }
                Keys.onTabPressed: (event) => {
                    return event.accepted = !!(event.modifiers & Qt.ShiftModifier) && heading.firstRow >= 0 && list.tabFrom(heading.firstRow, true, false);
                }
                objectName: "toggleGroup_" + heading.section
                visible: list.foldable
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                leftAligned: true
                text: (list.groupFolders ? app.musicFolderLabel(heading.section) : heading.section) + " · " + (list.groupRows[heading.section] || []).length
                tip: (list.folded[heading.section] ? "Expand " : "Collapse ") + heading.section
                symbol: ""
                contentInset: 12
                onClicked: list.toggleGroup(heading.section)
            }

            Rectangle {
                objectName: "groupExpander_" + heading.section
                visible: list.foldable
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                radius: Theme.shapeFull(height)
                color: list.folded[heading.section] ? Theme.surface : Theme.container
                Accessible.ignored: true

                Icon {
                    anchors.centerIn: parent
                    name: "chevron"
                    size: 18
                    rotation: list.folded[heading.section] ? 0 : 90

                    Behavior on rotation {
                        NumberAnimation {
                            duration: Theme.springFastSpatialMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springFastSpatial
                        }

                    }

                }

                TapHandler {
                    onTapped: list.toggleGroup(heading.section)
                }

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.fast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.fastEffectsCurve
                    }

                }

            }

            SungText {
                objectName: "groupHeading"
                visible: !list.foldable
                Layout.fillWidth: true
                Layout.leftMargin: 12
                text: heading.section
                color: Theme.muted
                font.pixelSize: Theme.titleSmall
                typeRole: "titleSmall"
                elide: Text.ElideRight
            }

            MButton {
                id: groupPlay

                Keys.onTabPressed: (event) => {
                    return event.accepted = !(event.modifiers & Qt.ShiftModifier) && heading.firstRow >= 0 && list.tabFrom(heading.firstRow, true, true);
                }
                objectName: "playGroup_" + heading.section
                visible: list.foldable
                symbol: "play"
                tip: "Play " + heading.section
                onClicked: app.playGroup(heading.section, list.groupFolders)
            }

        }

    }

    ScrollBar.vertical: MScrollBar {
    }

    delegate: TrackRow {
        required property var entry
        required property int index
        property bool foldedRow: list.foldable && !!list.folded[list.groupKey(entry)]

        objectName: (list.queueMode ? "queueRow_" : "trackRow_") + index
        height: foldedRow ? 0 : implicitHeight
        visible: !foldedRow && !pooled
        matchQuery: list.matchQuery
        track: entry
        rowIndex: list.queueMode ? index : app.collection.sourceIndex(index)
        queueMode: list.queueMode
        albumMode: list.albumRows
        albumArtist: list.albumArtist
        segmented: list.segmented
        firstInRun: index === 0 || ListView.section !== ListView.previousSection
        lastInRun: index === list.count - 1 || ListView.section !== ListView.nextSection
        selection: list.selection
        selectionIndex: index
        listOwner: list
        dragHub: list.dragHub
        onClicked: list.activate(index, entry)
        onDismissRequested: {
            if (list.queueMode) {
                app.removeQueue(rowIndex);
            }
        }
        onMenuRequested: (item, row, anchor) => {
            return list.menuRequested(item, row, anchor);
        }

        transform: Translate {
            y: list.dropIndex < 0 ? 0 : index >= list.dropIndex ? list.dropParting : -list.dropParting

            Behavior on y {
                enabled: app.motion

                NumberAnimation {
                    objectName: "trackDropGapMotion"
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

            }

        }

    }

}

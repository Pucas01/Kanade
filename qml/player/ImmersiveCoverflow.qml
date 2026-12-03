import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

ColumnLayout {
    id: flow

    property bool interactive: true
    readonly property int small: 48
    readonly property int large: Math.round(Math.max(72, Math.min(104, (Window.window ? Window.window.height : 800) * 0.11)))
    readonly property int cell: large + 16
    readonly property int reserved: large + 58
    readonly property int centeredIndex: covers.currentIndex

    signal showAllRequested()

    objectName: "immersiveCoverflow"
    spacing: 6

    ListView {
        id: covers

        property bool recentering: false
        property bool keyboardMove: false
        property bool coverflowNavigation: true
        property int keyboardIndex: -1

        function center(animate) {
            if (app.currentIndex < 0 || app.currentIndex >= count)
                return ;

            if (animate) {
                currentIndex = app.currentIndex;
                return ;
            }
            recentering = true;
            currentIndex = app.currentIndex;
            keyboardIndex = app.currentIndex;
            positionViewAtIndex(app.currentIndex, ListView.Center);
            recentering = false;
        }

        function focusCover(index) {
            if (count < 1)
                return ;

            keyboardIndex = Math.max(0, Math.min(count - 1, index));
            keyboardMove = true;
            settle.stop();
            currentIndex = keyboardIndex;
        }

        objectName: "coverflowView"
        Layout.fillWidth: true
        Layout.preferredHeight: flow.large + 16
        orientation: ListView.Horizontal
        model: app.queue
        clip: false
        reuseItems: true
        cacheBuffer: flow.cell * 4
        boundsBehavior: Flickable.StopAtBounds
        interactive: flow.interactive
        snapMode: ListView.SnapToItem
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: (width - flow.cell) / 2
        preferredHighlightEnd: (width + flow.cell) / 2
        highlightFollowsCurrentItem: false
        activeFocusOnTab: true
        Accessible.role: Accessible.List
        Accessible.name: {
            const index = keyboardIndex >= 0 ? keyboardIndex : currentIndex;
            const item = index >= 0 ? app.queue.get(index) : null;
            return "Up next" + (item ? ", " + (item.title || "Track") + ", " + (index + 1) + " of " + count : "");
        }
        Component.onCompleted: center(false)
        onCountChanged: {
            if (!moving && !flicking) {
                Qt.callLater(covers.center, false);
            }
        }
        onDraggingChanged: {
            if (dragging) {
                keyboardMove = false;
            }
        }
        onMovementEnded: {
            if (!keyboardMove) {
                keyboardIndex = currentIndex;
                settle.restart();
            }
        }
        onActiveFocusChanged: {
            if (activeFocus) {
                keyboardIndex = currentIndex;
            } else if (keyboardMove) {
                keyboardMove = false;
                center(true);
            }
        }
        Keys.onLeftPressed: (event) => {
            focusCover(keyboardIndex - 1);
            event.accepted = true;
        }
        Keys.onRightPressed: (event) => {
            focusCover(keyboardIndex + 1);
            event.accepted = true;
        }
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Home) {
                focusCover(0);
                event.accepted = true;
            } else if (event.key === Qt.Key_End) {
                focusCover(count - 1);
                event.accepted = true;
            }
        }
        Keys.onReturnPressed: (event) => {
            if (keyboardIndex >= 0) {
                app.playAt(keyboardIndex);
                event.accepted = true;
            }
        }
        Keys.onEnterPressed: (event) => {
            if (keyboardIndex >= 0) {
                app.playAt(keyboardIndex);
                event.accepted = true;
            }
        }
        Keys.onSpacePressed: (event) => {
            if (keyboardIndex >= 0) {
                app.playAt(keyboardIndex);
                event.accepted = true;
            }
        }

        Connections {
            function onTrackChanged() {
                covers.center(true);
            }

            target: app
        }

        Timer {
            id: settle

            objectName: "coverflowSettle"
            interval: 200
            onTriggered: {
                if (!covers.moving && !covers.dragging && covers.currentIndex >= 0 && covers.currentIndex !== app.currentIndex) {
                    app.playAt(covers.currentIndex);
                }
            }
        }

        highlight: Item {
            width: flow.cell
            height: covers.height
            x: covers.currentItem ? covers.currentItem.x : 0

            Behavior on x {
                enabled: app.motion && !covers.recentering

                NumberAnimation {
                    objectName: "coverflowHighlightMotion"
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

            }

        }

        delegate: Item {
            id: cellItem

            required property var entry
            required property int index
            property bool pooled: false
            readonly property bool coverflowNavigation: true
            readonly property real distance: Math.abs((x + width / 2) - (covers.contentX + covers.width / 2)) / flow.cell
            readonly property real emphasis: Math.max(0, 1 - Math.min(1, distance))
            readonly property real coverSize: flow.small + (flow.large - flow.small) * emphasis
            readonly property bool playing: index === app.currentIndex

            objectName: "coverflowItem_" + index
            visible: !pooled
            ListView.onPooled: pooled = true
            ListView.onReused: pooled = false
            Accessible.role: Accessible.ListItem
            Accessible.name: (entry.title || "Track") + ", " + (index + 1) + " of " + covers.count
            width: flow.cell
            height: covers.height

            AbstractButton {
                anchors.centerIn: parent
                width: cellItem.coverSize
                height: cellItem.coverSize
                focusPolicy: Qt.NoFocus
                hoverEnabled: true
                Accessible.name: (cellItem.entry.title || "Track") + " · " + (cellItem.entry.artist || "")
                onClicked: app.playAt(cellItem.index)
                background: null

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -4
                    radius: Math.max(10, cellItem.coverSize * 0.12) + 4
                    color: "transparent"
                    border.width: (covers.activeFocus && cellItem.index === covers.keyboardIndex) || cellItem.playing ? 2 : 0
                    border.color: Theme.focusRing
                }

                contentItem: Artwork {
                    objectName: "coverflowArt_" + cellItem.index
                    url: cellItem.entry.art || ""
                    radius: Math.max(8, cellItem.coverSize * 0.12)
                    pixels: 260
                    opacity: cellItem.playing ? 1 : 0.55 + 0.45 * cellItem.emphasis
                }

            }

        }

    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Item {
            Layout.preferredWidth: showAll.width
        }

        KanadeText {
            objectName: "coverflowLabel"
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            color: Theme.muted
            font.pixelSize: Theme.bodySmall
            text: {
                const item = app.queue.get(covers.currentIndex);
                return covers.currentIndex < 0 ? "" : item.title || "";
            }
        }

        MButton {
            id: showAll

            objectName: "coverflowShowAll"
            text: "Show all"
            tip: "Open the full queue"
            onClicked: flow.showAllRequested()
        }

    }

}

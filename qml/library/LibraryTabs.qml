import QtQuick
import QtQuick.Controls
import "../material"

Flickable {

    id: tabs

    property string currentKey: "favorites"
    property string pendingKey: ""
    readonly property string shownKey: pendingKey || currentKey
    property int focusIndex: -1
    property bool secondary: false
    property string dotKey: ""
    property var entries: [{
        "label": "Liked songs",
        "key": "favorites",
        "name": "likedTab"
    }, {
        "label": "Playlists",
        "key": "playlists",
        "name": "playlistsTab"
    }, {
        "label": "Local files",
        "key": "files",
        "name": "localFilesTab"
    }, {
        "label": "Mixes",
        "key": "mixes",
        "name": "mixesTab"
    }, {
        "label": "History",
        "key": "history",
        "name": "historyTab"
    }, {
        "label": "Music server",
        "key": "server",
        "name": "serverTab"
    }]
    readonly property var spotifyEntries: [{
        "label": "Liked songs",
        "key": "sp-liked",
        "name": "spotifyLikedTab"
    }, {
        "label": "Playlists",
        "key": "sp-playlists",
        "name": "spotifyPlaylistsTab"
    }, {
        "label": "Albums",
        "key": "sp-albums",
        "name": "spotifyAlbumsTab"
    }, {
        "label": "Artists",
        "key": "sp-artists",
        "name": "spotifyArtistsTab"
    }]
    readonly property var shownEntries: app.source === "spotify" ? spotifyEntries : app.youtubeAccount ? entries.slice(0, 2).concat([{
        "label": "Albums",
        "key": "yt-albums",
        "name": "youtubeAlbumsTab"
    }, {
        "label": "Artists",
        "key": "yt-artists",
        "name": "youtubeArtistsTab"
    }], entries.slice(2)) : entries
    readonly property Item selectedTab: {
        tabs.shownKey;
        for (let i = 0; i < tabItems.count; ++i) {
            const item = tabItems.itemAt(i);
            if (item && item.selected)
                return item;

        }
        return null;
    }

    signal chosen(string key)

    function choose(key) {
        pendingKey = key !== currentKey ? key : "";
        chosen(key);
    }

    function reveal(item) {
        let offset = contentX;
        if (item.x < offset)
            offset = item.x;
        else if (item.x + item.width > offset + width)
            offset = item.x + item.width - width;
        contentX = Math.max(0, Math.min(offset, Math.max(0, contentWidth - width)));
    }

    function resetFocusStop() {
        for (let i = 0; i < tabItems.count; ++i) if (tabItems.itemAt(i) && tabItems.itemAt(i).activeFocus) {
            return ;
        }
        focusIndex = -1;
    }

    function revealSelected() {
        for (let i = 0; i < tabItems.count; ++i) {
            const item = tabItems.itemAt(i);
            if (item && item.activeFocus) {
                reveal(item);
                return ;
            }
        }
        for (let i = 0; i < tabItems.count; ++i) {
            const item = tabItems.itemAt(i);
            if (item && item.selected) {
                reveal(item);
                return ;
            }
        }
    }

    onCurrentKeyChanged: pendingKey = ""
    implicitHeight: 48
    contentWidth: row.width
    contentHeight: height
    flickableDirection: Flickable.HorizontalFlick
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    Accessible.role: Accessible.PageTabList
    Accessible.name: "Library"
    onWidthChanged: Qt.callLater(revealSelected)
    onVisibleChanged: {
        if (visible) {
            Qt.callLater(revealSelected);
        } else {
            pendingKey = "";
        }
    }

    Rectangle {
        objectName: "tabDivider"
        x: tabs.contentX
        y: tabs.height - height
        width: tabs.width
        height: 1
        color: Theme.outlineVariant
    }

    Rectangle {
        id: indicator

        readonly property real targetWidth: !tabs.selectedTab ? 0 : tabs.secondary ? tabs.selectedTab.width : Math.max(24, tabs.selectedTab.labelWidth)
        readonly property real targetX: tabs.selectedTab ? tabs.selectedTab.x + (tabs.selectedTab.width - targetWidth) / 2 : 0
        property bool placed: false

        objectName: "tabIndicator"
        onTargetWidthChanged: {
            if (targetWidth > 0) {
                Qt.callLater(() => {
                return indicator.placed = true;
            });
            }
        }
        visible: !!tabs.selectedTab
        x: targetX
        width: targetWidth
        y: tabs.height - height
        z: 1
        height: tabs.secondary ? Theme.tabIndicatorSecondary : Theme.tabIndicatorPrimary
        topLeftRadius: height
        topRightRadius: height
        bottomLeftRadius: 0
        bottomRightRadius: 0
        color: Theme.primary

        Behavior on x {
            enabled: indicator.placed

            NumberAnimation {
                duration: Theme.springSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springSpatial
            }

        }

        Behavior on width {
            enabled: indicator.placed

            NumberAnimation {
                duration: Theme.springSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springSpatial
            }

        }

    }

    Row {
        id: row

        Repeater {
            id: tabItems

            model: tabs.shownEntries

            AbstractButton {
                id: tab

                required property var modelData
                required property int index
                readonly property bool libraryNavigation: true
                readonly property real labelWidth: label.implicitWidth
                readonly property bool selected: tabs.shownKey === modelData.key || (!tabs.secondary && modelData.key === "files" && tabs.shownKey.startsWith("local-")) || (modelData.key === "mixes" && tabs.shownKey.startsWith("mix-"))

                function moveFocus(offset) {
                    tabItems.itemAt((index + offset + tabItems.count) % tabItems.count).forceActiveFocus(Qt.TabFocusReason);
                }

                objectName: modelData.name
                text: modelData.label
                implicitWidth: label.implicitWidth + 32 + (tabBadge.visible ? tabBadge.width + 8 : 0)
                implicitHeight: tabs.implicitHeight
                hoverEnabled: true
                focusPolicy: (tabs.focusIndex < 0 ? selected : tabs.focusIndex === index) ? Qt.StrongFocus : Qt.ClickFocus
                Accessible.role: Accessible.PageTab
                Accessible.name: text
                Accessible.selected: selected
                onClicked: tabs.choose(modelData.key)
                onActiveFocusChanged: {
                    if (activeFocus) {
                        tabs.focusIndex = index;
                        tabs.reveal(tab);
                    } else {
                        Qt.callLater(tabs.resetFocusStop);
                    }
                }
                onSelectedChanged: {
                    if (selected) {
                        tabs.focusIndex = index;
                        Qt.callLater(() => {
                            return tabs.reveal(tab);
                        });
                    }
                }
                Keys.onLeftPressed: moveFocus(-1)
                Keys.onRightPressed: moveFocus(1)
                Keys.onReturnPressed: clicked()
                Keys.onEnterPressed: clicked()
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                        tabItems.itemAt(event.key === Qt.Key_Home ? 0 : tabItems.count - 1).forceActiveFocus(Qt.TabFocusReason);
                        event.accepted = true;
                    }
                }

                MFocusRing {
                    objectName: "tabFocusRing"
                    inward: true
                    targetRadius: Theme.shapeSmall
                    visible: tab.visualFocus
                }

                background: Rectangle {
                    color: tabs.secondary ? Theme.text : Theme.primary
                    opacity: tab.down || tab.visualFocus ? Theme.pressedOpacity : tab.hovered ? Theme.hoverOpacity : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.fast
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.fastEffectsCurve
                        }

                    }

                }

                contentItem: Item {
                    Row {
                        anchors.centerIn: parent
                        spacing: 8

                        SungText {
                            id: label

                            anchors.verticalCenter: parent.verticalCenter
                            text: tab.text
                            typeRole: "titleSmall"
                            font.pixelSize: Theme.titleSmall
                            color: !tab.selected ? Theme.muted : tabs.secondary ? Theme.text : Theme.primary

                            Behavior on color {
                                ColorAnimation {
                                    duration: tab.selected ? Theme.springEffectsMs : Theme.springFastEffectsMs
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: tab.selected ? Theme.springEffects : Theme.springFastEffects
                                }

                            }

                        }

                        MBadge {
                            id: tabBadge

                            objectName: "tabBadge_" + tab.modelData.key
                            anchors.verticalCenter: parent.verticalCenter
                            present: tabs.dotKey === tab.modelData.key || tab.modelData.badge !== undefined
                            count: tab.modelData.badge === undefined ? -1 : tab.modelData.badge
                            subject: tab.text
                        }

                    }

                }

            }

        }

    }

}

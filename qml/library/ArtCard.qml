import QtQuick
import QtQuick.Controls
import "../material"
import "../player"

Item {
    id: card

    readonly property string albumCardId: track.id || track.browseId || ""
    property var track: ({
    })
    property var openHandler: null
    property real corner: Theme.shapeLargeIncreased
    property real parallax: 0
    readonly property string countLabel: track.count >= 0 ? track.count + (track.count === 1 ? " track" : " tracks") : ""
    readonly property bool playableCover: !!(track.videoId || track.localPath || (track.spotifyUri && track.kind === "song")) || ["album", "playlist", "local", "local-album", "local-artist"].indexOf(track.kind) >= 0
    readonly property bool loadingCover: !!app.coverPlayId && app.coverPlayId === (track.browseId || track.id || "")
    property bool pooled: false

    signal menuRequested(var item, var anchor)

    width: 180
    height: width + 68
    visible: !pooled
    GridView.onPooled: pooled = true
    GridView.onReused: pooled = false

    Item {
        id: art

        property real radius: (card.track.kind === "artist" || card.track.kind === "local-artist") ? Theme.shapeFull(width) : card.corner
        readonly property string shape: ""
        readonly property bool mosaic: !!card.track.artworks && card.track.artworks.length > 0

        width: parent.width
        height: width

        Artwork {
            anchors.fill: parent
            url: card.track.art || ""
            radius: art.radius
            shape: art.shape
            pixels: 400
            visible: !art.mosaic
        }

        Loader {
            anchors.fill: parent
            active: art.mosaic

            sourceComponent: PlaylistCover {
                artworks: card.track.artworks
                radius: art.radius
            }

        }

        transform: Translate {
            x: card.parallax * 7
        }

    }

    HoverHandler {
        id: hover
    }

    AbstractButton {
        id: openCard

        objectName: "openCollectionCard"
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        anchors.fill: art
        Accessible.name: card.track.title || "Open collection"
        onClicked: {
            if (card.openHandler)
                card.openHandler(card.track, art);
            else
                app.open(card.track);
        }

        background: Item {
            MFocusRing {
                objectName: "cardFocusRing"
                targetRadius: art.radius
                visible: openCard.visualFocus
            }

        }

    }

    MButton {
        id: cardAction

        objectName: "cardAction"
        anchors.right: art.right
        anchors.bottom: art.bottom
        anchors.margins: 12
        busy: card.loadingCover
        symbol: card.playableCover ? "play" : "chevron"
        tip: (card.playableCover ? "Play " : "Open ") + (card.track.title || "")
        filled: true
        opacity: hover.hovered || openCard.visualFocus || cardAction.visualFocus || card.loadingCover ? 1 : 0
        visible: opacity > 0
        onClicked: {
            if (card.playableCover)
                app.playCover(card.track);
            else
                app.open(card.track);
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.fast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

        }

    }

    MButton {
        objectName: "cardPinAction"
        anchors.right: art.right
        anchors.top: art.top
        anchors.margins: 12
        symbol: "pin"
        tonal: true
        toggle: true
        selected: {
            app.pins;
            return app.isPinned(card.track);
        }
        tip: selected ? "Unpin from Home" : "Pin to Home"
        visible: !String(card.track.kind).startsWith("local-") && !(card.track.videoId || card.track.localPath) && (hover.hovered || openCard.activeFocus || cardAction.activeFocus || activeFocus || selected)
        onClicked: app.togglePin(card.track)
    }

    MatchText {
        anchors.top: art.bottom
        anchors.topMargin: 12
        width: parent.width
        revealFocused: openCard.activeFocus
        sourceText: card.track.title || ""
        font.pixelSize: Theme.bodyLarge
        emphasized: true
    }

    MatchText {
        objectName: "cardSubtitle"
        anchors.top: art.bottom
        anchors.topMargin: 36
        width: parent.width
        sourceText: card.countLabel ? ((card.track.artist ? card.track.artist + " · " : "") + card.countLabel) : card.track.artist || (card.track.smart ? "Smart playlist" : card.track.kind === "album" ? "Album" : (card.track.kind === "artist" || card.track.kind === "local-artist") ? "Artist" : "Playlist")
        font.pixelSize: Theme.bodySmall
        color: Theme.muted
    }

}

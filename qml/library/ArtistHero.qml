import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"
import "../player"

Item {
    id: hero

    property real collapse: 0
    readonly property real baseExpandedHeight: Math.min(216, window.height * 0.26)
    readonly property real expandedHeight: Math.max(baseExpandedHeight, details.implicitHeight + 2 * details.spacing)
    readonly property real collapsedHeight: 72
    readonly property real portrait: (baseExpandedHeight - 96) * (1 - collapse) + 48 * collapse

    objectName: "artistHero"
    implicitHeight: expandedHeight * (1 - collapse) + collapsedHeight * collapse
    clip: true

    AmbientBackdrop {
        objectName: "artistHeroBackdrop"
        anchors.fill: parent
        url: app.cover || ""
        scrim: Theme.surfaceLow
        dim: 0.82
        corner: 28
        opacity: 1 - hero.collapse
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        spacing: 20

        Artwork {
            objectName: "artistHeroPortrait"
            Layout.preferredWidth: hero.portrait
            Layout.preferredHeight: hero.portrait
            Layout.alignment: Qt.AlignVCenter
            visible: !!app.cover
            url: app.cover
            radius: width / 2
            pixels: 384

            AbstractButton {
                anchors.fill: parent
                objectName: "inspectArtistPortrait"
                Accessible.name: "View artist picture"
                focusPolicy: Qt.StrongFocus
                onClicked: artworkViewer.inspect(app.cover)

                background: Item {
                    MFocusRing {
                        targetRadius: width / 2
                        visible: parent.parent.visualFocus
                    }

                }

            }

        }

        ColumnLayout {
            id: details

            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.alignment: Qt.AlignVCenter
            spacing: 8

            KanadeText {
                objectName: "artistHeroName"
                heading: true
                scaled: true
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: app.title
                font.pixelSize: Theme.displaySmall - (Theme.displaySmall - Theme.titleLarge) * hero.collapse
                emphasized: true
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight

                Behavior on font.pixelSize {
                    id: typeSizeBehavior

                    enabled: app.motion

                    NumberAnimation {
                        objectName: "artistHeroTypeMotion"
                        duration: Theme.springSpatialMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.springSpatial
                    }

                }

            }

            KanadeText {
                objectName: "artistHeroSummary"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                visible: !!app.artistInfo.summary
                opacity: 1 - hero.collapse
                Layout.maximumHeight: implicitHeight * (1 - hero.collapse)
                clip: true
                text: app.artistInfo.summary || ""
                color: Theme.muted
                font.pixelSize: Theme.bodyMedium
                elide: Text.ElideRight
            }

            Flow {
                objectName: "artistHeroActions"
                spacing: 12
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                visible: hero.collapse < 0.75
                opacity: 1 - hero.collapse
                Layout.maximumHeight: implicitHeight * (1 - hero.collapse)
                clip: true

                MButton {
                    objectName: "artistHeroPlay"
                    focusPolicy: hero.collapse > 0 ? Qt.NoFocus : Qt.StrongFocus
                    text: "Play"
                    symbol: "play"
                    filled: true
                    enabled: app.collection.count > 0
                    onClicked: app.playCollection(0)
                }

                MButton {
                    objectName: "artistHeroShuffle"
                    focusPolicy: hero.collapse > 0 ? Qt.NoFocus : Qt.StrongFocus
                    text: "Shuffle"
                    symbol: "shuffle"
                    elevated: true
                    enabled: app.collection.count > 1
                    onClicked: {
                        app.shuffle = true;
                        app.playCollection(Math.floor(Math.random() * app.collection.count));
                    }
                }

            }

        }

        MButton {
            objectName: "artistHeroPin"
            symbol: "pin"
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 4
            visible: !!app.collectionItem.id
            selected: {
                app.pins;
                return app.isPinned(app.collectionItem);
            }
            tip: selected ? "Unpin from Home" : "Pin to Home"
            onClicked: app.togglePin(app.collectionItem)
        }

        MButton {
            objectName: "artistHeroRefresh"
            symbol: "refresh"
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 4
            busy: app.busy && app.results.count > 0
            tip: "Refresh"
            enabled: !app.busy
            onClicked: app.refresh()
        }

    }

    Behavior on implicitHeight {
        enabled: app.motion && !tracks.moving

        NumberAnimation {
            objectName: "artistHeroHeightMotion"
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

}

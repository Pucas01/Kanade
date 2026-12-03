
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

MDialog {
    id: dialog

    property int days: 7
    property string day: ""
    property var stats: ({
    })
    readonly property var periods: [{
        "key": 7,
        "label": "Week"
    }, {
        "key": 30,
        "label": "Month"
    }, {
        "key": 365,
        "label": "Year"
    }, {
        "key": 0,
        "label": "All time"
    }]
    property string ranking: "artists"

    function refresh() {
        stats = day ? app.listeningStatsOn(day) : app.listeningStats(days);
        calendar.refresh();
    }

    function spell(seconds) {
        if (!seconds)
            return "0 min";

        const hours = Math.floor(seconds / 3600), minutes = Math.round(seconds % 3600 / 60);
        if (hours >= 100)
            return hours + " hr";

        return hours > 0 ? hours + " hr " + minutes + " min" : Math.max(1, minutes) + " min";
    }

    objectName: "listeningStatsDialog"
    title: "Listening"
    modal: true
    width: fitWidth(560)
    height: Math.min(780, parent ? parent.height - 48 : 780)
    standardButtons: Dialog.Close
    onAboutToShow: {
        day = "";
        refresh();
    }

    Connections {
        function onLibraryChanged() {
            if (dialog.visible)
                dialog.refresh();

        }

        target: app
    }

    Flickable {
        MSmoothWheel {}
        id: bodyScroll

        objectName: "statsScroll"
        anchors.fill: parent
        contentHeight: body.height
        interactive: contentHeight > height
        clip: interactive
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: body

            objectName: "statsBody"
            width: bodyScroll.width - (bodyScroll.interactive ? bodyScroll.ScrollBar.vertical.width + Theme.spaceSmall : 0)
            height: Math.max(bodyScroll.height, implicitHeight)
            spacing: 12

            MSegmentedControl {
                objectName: "statsPeriod"
                Layout.fillWidth: true
                accessibleName: "Period"
                options: dialog.periods.map((p) => {
                    return ({
                        "key": p.key,
                        "label": p.label,
                        "name": "statsPeriod_" + p.key
                    });
                })
                value: dialog.day ? undefined : dialog.days
                onChosen: (key) => {
                    dialog.day = "";
                    dialog.days = key;
                    dialog.refresh();
                }
            }

            GridLayout {
                objectName: "statsFigures"
                Layout.fillWidth: true
                columns: width < 520 ? 2 : 4
                columnSpacing: 12
                rowSpacing: 12

                Repeater {
                    model: [{
                        "name": "statsTime",
                        "label": "Listened",
                        "value": dialog.spell(dialog.stats.seconds || 0)
                    }, {
                        "name": "statsPlays",
                        "label": "Plays",
                        "value": String(dialog.stats.plays || 0)
                    }, {
                        "name": "statsSongs",
                        "label": "Songs",
                        "value": String(dialog.stats.songs || 0)
                    }, {
                        "name": "statsArtists",
                        "label": "Artists",
                        "value": String(dialog.stats.artists || 0)
                    }]

                    MCard {
                        id: figure

                        required property var modelData

                        objectName: modelData.name
                        variant: "filled"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 84
                        Layout.minimumHeight: 72
                        radius: Theme.shapeLargeIncreased
                        color: Theme.primaryFixed

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 2

                            KanadeText {
                                text: figure.modelData.label
                                color: Theme.primaryFixedVariantText
                                font.pixelSize: Theme.labelMedium
                            }

                            KanadeText {
                                objectName: figure.modelData.name + "Value"
                                text: figure.modelData.value
                                color: Theme.primaryFixedText
                                font.pixelSize: Theme.headlineSmall
                                emphasized: true
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                        }

                    }

                }

            }

            ListeningCalendar {
                id: calendar

                Layout.fillWidth: true
                selected: dialog.day
                spell: dialog.spell
                onChosen: (date) => {
                    dialog.day = date;
                    dialog.refresh();
                }
            }

            MSegmentedControl {
                objectName: "statsRanking"
                Layout.fillWidth: true
                accessibleName: "Ranking"
                options: [{
                    "key": "artists",
                    "label": "Artists",
                    "name": "statsRanking_artists"
                }, {
                    "key": "albums",
                    "label": "Albums",
                    "name": "statsRanking_albums"
                }, {
                    "key": "songs",
                    "label": "Songs",
                    "name": "statsRanking_songs"
                }]
                value: dialog.ranking
                onChosen: (key) => {
                    return dialog.ranking = key;
                }
            }

            ListView {
                MSmoothWheel {}
                id: rankings

                objectName: "statsRankingList"
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 140
                clip: true
                spacing: 4
                reuseItems: true
                model: dialog.ranking === "artists" ? (dialog.stats.topArtists || []) : dialog.ranking === "albums" ? (dialog.stats.topAlbums || []) : (dialog.stats.topSongs || [])

                KanadeText {
                    objectName: "statsEmpty"
                    anchors.centerIn: parent
                    visible: rankings.count === 0
                    text: dialog.stats.totalOnly ? "Only the total is kept for this day" : dialog.day ? "Nothing played on this day" : dialog.days > 0 ? "Nothing played in this period" : "Nothing played yet"
                    color: Theme.muted
                }

                ScrollBar.vertical: MScrollBar {
                }

                delegate: Rectangle {
                    required property var modelData
                    required property int index

                    objectName: "statsRow_" + index
                    width: rankings.width
                    height: 56
                    radius: Theme.shapeMedium
                    color: index % 2 === 0 ? Theme.container : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        KanadeText {
                            text: String(parent.parent.index + 1)
                            color: Theme.muted
                            font.pixelSize: Theme.labelMedium
                            font.features: {
                                "tnum": 1
                            }
                            Layout.preferredWidth: 20
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            KanadeText {
                                text: parent.parent.parent.modelData.name
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                emphasized: true
                            }

                            KanadeText {
                                text: parent.parent.parent.modelData.subtitle || ""
                                visible: !!text
                                color: Theme.muted
                                font.pixelSize: Theme.labelMedium
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                        }

                        KanadeText {
                            text: dialog.spell(parent.parent.modelData.seconds)
                            color: Theme.muted
                            font.pixelSize: Theme.labelMedium
                            font.features: {
                                "tnum": 1
                            }
                        }

                    }

                }

            }

        }

        ScrollBar.vertical: MScrollBar {
            visible: bodyScroll.interactive
        }

    }

}

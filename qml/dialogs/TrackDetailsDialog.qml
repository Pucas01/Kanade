import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

MDialog {
    id: dialog

    property var details: []
    property var inspectedTrack: ({
    })

    function inspect(track) {
        inspectedTrack = track;
        details = app.trackDetails(track);
        open();
    }

    objectName: "trackDetailsDialog"
    title: "Track details"
    modal: true
    standardButtons: Dialog.Close
    width: fitWidth(520)
    height: fitHeight(560)
    onClosed: details = []

    Connections {
        function onQualityChanged() {
            if (dialog.visible)
                dialog.details = app.trackDetails(dialog.inspectedTrack);

        }

        function onTrackChanged() {
            if (dialog.visible)
                dialog.details = app.trackDetails(dialog.inspectedTrack);

        }

        target: app
    }

    Loader {
        anchors.fill: parent
        active: dialog.built

        sourceComponent: Component {
            ScrollView {
                MSmoothWheel {}
                id: scroll

                objectName: "detailsScroll"
                anchors.fill: parent
                clip: true
                contentWidth: availableWidth
                contentHeight: fields.implicitHeight
                rightPadding: 10

                ColumnLayout {
                    id: fields

                    width: scroll.availableWidth
                    spacing: 16

                    Repeater {
                        model: dialog.details

                        ColumnLayout {
                            required property var modelData

                            Layout.fillWidth: true
                            spacing: 4

                            KanadeText {
                                text: modelData.label
                                color: Theme.muted
                                font.pixelSize: Theme.labelMedium
                                labelRole: true
                            }

                            TextEdit {
                                Layout.fillWidth: true
                                text: modelData.value
                                textFormat: TextEdit.PlainText
                                readOnly: true
                                selectByMouse: true
                                wrapMode: TextEdit.Wrap
                                color: Theme.text
                                selectionColor: Theme.textSelection
                                selectedTextColor: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.bodyLarge
                                Accessible.name: modelData.label + ": " + modelData.value
                            }

                        }

                    }

                }

                ScrollBar.vertical: MScrollBar {
                    parent: scroll
                    x: scroll.width - width
                    height: scroll.availableHeight
                    orientation: Qt.Vertical
                }

            }

        }

    }

}

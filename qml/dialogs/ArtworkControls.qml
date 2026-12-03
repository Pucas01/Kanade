import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"
import "../player"

MDialog {
    id: dialog

    signal chooseFile()
    signal inspectRequested(string url)

    objectName: "artworkControls"
    title: "Artwork"
    modal: true
    standardButtons: Dialog.Close
    width: fitWidth(440)
    height: fitHeight(implicitHeight)
    contentHeight: bodyLoader.implicitHeight

    Loader {
        id: bodyLoader

        anchors.fill: parent
        active: dialog.built

        sourceComponent: Component {
            ScrollView {
                MSmoothWheel {}
                implicitHeight: bodyColumn.implicitHeight
                contentWidth: availableWidth
                clip: true

                ColumnLayout {
                    id: bodyColumn

                    width: parent.width
                    spacing: 8

                    Artwork {
                        objectName: "coverPreview"
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 128
                        Layout.preferredHeight: 128
                        url: app.current.art || ""
                        motionUrl: dialog.visible ? app.currentMotionArt : ""
                        pixels: 384
                        radius: Theme.shapeExtraLarge
                        fit: app.currentArtworkFit

                        AbstractButton {
                            objectName: "inspectArtworkButton"
                            anchors.fill: parent
                            enabled: !!app.current.art
                            focusPolicy: Qt.StrongFocus
                            hoverEnabled: true
                            Accessible.name: "View artwork"
                            onClicked: {
                                dialog.close();
                                dialog.inspectRequested(app.current.art);
                            }

                            Icon {
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: 8
                                name: "expand"
                                visible: parent.hovered || parent.visualFocus
                            }

                            MTooltip {
                                visible: parent.hovered
                                text: "View artwork"
                                delay: 650
                            }

                            background: Item {
                                MFocusRing {
                                    targetRadius: Theme.shapeExtraLarge
                                    visible: parent.parent.visualFocus
                                }

                            }

                        }

                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter

                        MChip {
                            objectName: "artworkFill"
                            text: "Fill"
                            selected: !app.currentArtworkFit
                            onClicked: app.currentArtworkFit = false
                        }

                        MChip {
                            objectName: "artworkFit"
                            text: "Fit"
                            selected: app.currentArtworkFit
                            onClicked: app.currentArtworkFit = true
                        }

                    }

                    KanadeText {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        text: app.artworkStatus
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.muted
                    }

                    MButton {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        text: "View source album"
                        visible: !!app.artworkPage
                        onClicked: Qt.openUrlExternally(app.artworkPage)
                    }

                    MButton {
                        objectName: "retryArtworkButton"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        text: "Find cover again"
                        enabled: !!app.current.videoId
                        onClicked: app.retryArtwork()
                    }

                    MButton {
                        objectName: "chooseArtworkButton"
                        tonal: true
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        text: "Choose local animation…"
                        onClicked: dialog.chooseFile()
                    }

                    MButton {
                        objectName: "rejectArtworkButton"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        text: "Disable for this song"
                        enabled: !!app.currentMotionArt
                        onClicked: app.rejectArtwork()
                    }

                    MButton {
                        objectName: "resetArtworkButton"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        text: "Use automatic cover"
                        onClicked: app.resetArtworkChoice()
                    }

                }

                ScrollBar.vertical: MScrollBar {
                }

            }

        }

    }

}

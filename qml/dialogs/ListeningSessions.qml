import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

MDialog {
    id: dialog

    property var selectedSession: ({
    })
    property string action: ""

    objectName: "sessionsDialog"
    title: "Listening sessions"
    modal: true
    width: fitWidth(560)
    height: fitHeight(implicitHeaderHeight + implicitFooterHeight + topPadding + bottomPadding + (body.item ? body.item.implicitHeight : 88))
    standardButtons: Dialog.Close
    scrollSource: body.item ? body.item.scrolling : null

    Loader {
        id: body

        anchors.fill: parent
        active: dialog.built

        sourceComponent: Component {
            Item {
                readonly property Flickable scrolling: list

                implicitHeight: contentColumn.implicitHeight

                ColumnLayout {
                    id: contentColumn

                    width: parent.width
                    height: Math.min(implicitHeight, parent.height)
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true

                        MTextField {
                            id: nameField

                            objectName: "sessionName"
                            Layout.fillWidth: true
                            placeholderText: "Session name"
                            maximumLength: 80
                            Accessible.name: "New session name"
                            onAccepted: saveButton.clicked()
                        }

                        MButton {
                            id: saveButton

                            objectName: "saveSessionButton"
                            text: "Save queue"
                            filled: true
                            enabled: app.queue.count > 0 && !!nameField.text.trim()
                            onClicked: {
                                if (enabled && app.saveSession(nameField.text))
                                    nameField.clear();

                            }
                        }

                    }

                    ListView {
                        MSmoothWheel {}
                        id: list

                        objectName: "sessionsList"
                        Layout.fillWidth: true
                        Layout.fillHeight: count > 0
                        Layout.preferredHeight: count > 0 ? count * 96 - 8 : emptyMessage.implicitHeight
                        clip: true
                        spacing: 8
                        reuseItems: true
                        model: dialog.visible ? app.sessions : []

                        KanadeText {
                            id: emptyMessage

                            objectName: "sessionsEmpty"
                            width: list.width
                            visible: list.count === 0
                            text: "Save a queue to return to it later"
                            color: Theme.muted
                        }

                        ScrollBar.vertical: MScrollBar {
                        }

                        delegate: Rectangle {
                            property bool pooled: false
                            required property var modelData

                            visible: !pooled
                            ListView.onPooled: pooled = true
                            ListView.onReused: pooled = false
                            width: list.width
                            height: 88
                            radius: Theme.shapeLarge
                            color: Theme.high

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    KanadeText {
                                        text: modelData.title
                                        Layout.fillWidth: true
                                        emphasized: true
                                    }

                                    KanadeText {
                                        text: modelData.song || ""
                                        Layout.fillWidth: true
                                        color: Theme.muted
                                        font.pixelSize: Theme.bodySmall
                                    }

                                    KanadeText {
                                        text: modelData.count + (modelData.count === 1 ? " track · " : " tracks · ") + Math.floor(modelData.position / 60000) + ":" + String(Math.floor(modelData.position / 1000) % 60).padStart(2, "0")
                                        color: Theme.muted
                                        font.pixelSize: Theme.bodySmall
                                    }

                                }

                                MButton {
                                    objectName: "resumeSessionButton"
                                    symbol: "play"
                                    tip: "Resume session"
                                    onClicked: {
                                        dialog.selectedSession = modelData;
                                        dialog.action = "resume";
                                        sessionConfirmDialog.open();
                                    }
                                }

                                MButton {
                                    symbol: "more"
                                    tip: "Session actions"
                                    onClicked: {
                                        dialog.selectedSession = modelData;
                                        actions.popup(this);
                                    }
                                }

                            }

                        }

                    }

                }

            }

        }

    }

    MMenu {
        id: actions

        MMenuItem {
            text: "Update from current queue"
            enabled: app.queue.count > 0
            onTriggered: {
                dialog.action = "update";
                sessionConfirmDialog.open();
            }
        }

        MMenuItem {
            text: "Rename"
            onTriggered: {
                renameField.text = dialog.selectedSession.title;
                renameDialog.open();
            }
        }

        MMenuItem {
            text: "Delete"
            onTriggered: {
                dialog.action = "delete";
                sessionConfirmDialog.open();
            }
        }

    }

    MDialog {
        id: sessionConfirmDialog

        objectName: "sessionConfirm"
        anchors.centerIn: parent
        modal: true
        width: Math.min(440, dialog.width)
        title: dialog.action === "resume" ? "Replace the current queue?" : dialog.action === "update" ? "Replace this saved session?" : "Delete this session?"
        standardButtons: Dialog.Ok | Dialog.Cancel
        onAccepted: {
            if (dialog.action === "resume") {
                if (app.restoreSession(dialog.selectedSession.id))
                    dialog.close();

            } else if (dialog.action === "update") {
                app.saveSession(dialog.selectedSession.title, dialog.selectedSession.id);
            } else {
                app.deleteSession(dialog.selectedSession.id);
            }
        }
    }

    MDialog {
        id: renameDialog

        anchors.centerIn: parent
        modal: true
        width: Math.min(440, dialog.width)
        title: "Rename session"
        standardButtons: Dialog.Ok | Dialog.Cancel
        acceptEnabled: !!renameField.text.trim()
        initialFocus: renameField
        onAccepted: app.renameSession(dialog.selectedSession.id, renameField.text)

        MTextField {
            id: renameField

            width: parent.width
            maximumLength: 80
            Accessible.name: "Session name"
        }

    }

}

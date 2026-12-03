import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

MDialog {
    id: dialog

    property var browsers: []

    objectName: "youtubeSignInDialog"
    title: "Sign in to YouTube Music"
    modal: true
    standardButtons: Dialog.Close
    width: fitWidth(460)
    onAboutToShow: {
        browsers = app.youtubeBrowsers();
        app.dismissError();
    }

    Connections {
        function onSettingsChanged() {
            if (app.youtubeAccount && dialog.visible)
                dialog.close();

        }

        target: app
    }

    contentItem: ColumnLayout {
        spacing: 12

        KanadeText {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            color: Theme.muted
            text: "Log in on music.youtube.com in your browser, then choose that browser. Only the YouTube and Google cookies are read from its profile."
        }

        MButton {
            objectName: "youtubeOpenBrowser"
            text: "Open YouTube Music"
            ink: Theme.primary
            onClicked: Qt.openUrlExternally("https://music.youtube.com")
        }

        KanadeText {
            objectName: "youtubeBrowserEmpty"
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            color: Theme.muted
            visible: dialog.browsers.length === 0
            text: "No supported browser profile found. Import a cookies.txt in Settings instead."
        }

        Repeater {
            model: dialog.browsers

            MSettingRow {
                required property var modelData

                objectName: "youtubeBrowser_" + modelData.id
                text: modelData.name
                enabled: !app.youtubeSigningIn
                busy: app.youtubeSigningIn
                onClicked: app.signInYoutube(modelData.id)
            }

        }

        KanadeText {
            objectName: "youtubeSignInError"
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            color: Theme.error
            visible: !!app.error && !app.youtubeSigningIn
            text: app.error
        }

    }

}

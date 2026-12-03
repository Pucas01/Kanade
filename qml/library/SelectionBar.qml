
import QtQuick
import QtQuick.Layouts
import "../material"

MDockedToolbar {
    id: bar

    required property var view
    property bool canRemove: false

    property real reveal: view.selection.count > 0 ? 1 : 0

    visible: reveal > 0.001
    opacity: Math.min(1, reveal)
    clip: true
    implicitHeight: Theme.toolbarHeight * reveal
    objectName: "selectionToolbar"

    Behavior on reveal {
        NumberAnimation {
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

    MButton {
        symbol: "close"
        tip: "Clear selection · Esc"
        onClicked: bar.view.selection.clear()
    }

    KanadeText {
        text: bar.view.selection.count + " selected"
        Layout.fillWidth: true
        font.pixelSize: Theme.labelLarge
        labelRole: true
    }

    MButton {
        symbol: "next"
        tip: "Play selected next"
        onClicked: {
            const before = app.queue.count;
            app.enqueueItems(bar.view.selection.items(), true);
            if (app.queue.count > before)
                confirm();

        }
    }

    MButton {
        symbol: "queue"
        tip: "Add selected to queue"
        onClicked: {
            const before = app.queue.count;
            app.enqueueItems(bar.view.selection.items());
            if (app.queue.count > before)
                confirm();

        }
    }

    MButton {
        objectName: bar.view.queueMode ? "bulkQueuePlaylist" : "bulkCollectionPlaylist"
        symbol: "plus"
        tip: "Add selected to playlist"
        onClicked: bar.view.addSelected()
    }

    MButton {
        symbol: "remove"
        tip: "Remove selected · Delete"
        visible: bar.canRemove
        onClicked: bar.view.removeSelected()
    }

}

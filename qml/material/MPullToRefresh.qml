
import QtQuick

Item {
    id: refresher

    property Flickable target: null
    property bool busy: false
    property bool enabled: true
    readonly property real threshold: 80
    readonly property real pulled: target && enabled ? Math.max(0, -(target.contentY - target.originY) - target.topMargin) : 0
    readonly property real progress: Math.max(0, Math.min(1, pulled / threshold))
    readonly property bool armed: progress >= 1

    signal triggered()

    objectName: "pullToRefresh"
    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
    y: busy ? 16 : Math.min(refresher.threshold, refresher.pulled) - height
    width: 48
    height: 48
    visible: enabled && (pulled > 0 || busy)
    opacity: busy ? 1 : progress
    z: 20

    Connections {
        function onDraggingChanged() {
            if (!refresher.target.dragging && refresher.armed && !refresher.busy)
                refresher.triggered();

        }

        target: refresher.target
        enabled: refresher.enabled
    }

    MLoadingIndicator {
        objectName: "refreshIndicator"
        anchors.fill: parent
        running: true
        trackColor: Theme.primaryContainer
        ink: Theme.containerText
        progress: refresher.busy ? -1 : refresher.progress
        label: refresher.busy ? "Refreshing" : "Pull to refresh"
    }

    Behavior on y {
        enabled: app.motion && refresher.busy

        NumberAnimation {
            duration: Theme.springFastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastSpatial
        }

    }

}

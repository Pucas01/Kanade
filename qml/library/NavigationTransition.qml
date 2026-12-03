
import QtQuick
import "../material"

QtObject {
    id: root

    property Item target: null
    readonly property int leaveDuration: travel === 0 ? Theme.springFastEffectsMs : Theme.springSpatialMs
    readonly property int arriveDuration: Theme.springSpatialMs
    readonly property int totalDuration: leaveDuration + arriveDuration
    readonly property real arriveScale: 0.92
    readonly property real axisTravel: 30
    readonly property bool running: leave.running || arrive.running
    property var pending: null
    property real travel: 0
    property bool active: false
    property Connections motionSettings

    motionSettings: Connections {
        function onSettingsChanged() {
            if (app.motion || !root.running)
                return ;

            const wasLeaving = root.leave.running;
            root.settle();
            if (wasLeaving)
                root.swap();

        }

        target: app
    }

    property Animation leave

    leave: ParallelAnimation {
        onFinished: {
            root.swap();
            if (root.target) {
                root.target.scale = root.travel === 0 ? root.arriveScale : 1;
                root.target.shift = root.travel === 0 ? 0 : root.travel;
            }
            root.arrive.start();
        }

        NumberAnimation {
            objectName: "navLeaveFade"
            target: root.target
            property: "opacity"
            to: 0
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

        NumberAnimation {
            objectName: "navLeaveShift"
            target: root.target
            property: "shift"
            to: -root.travel
            duration: root.travel === 0 ? 0 : Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

    property Animation arrive

    arrive: ParallelAnimation {
        onFinished: root.active = false

        NumberAnimation {
            objectName: "navArriveFade"
            target: root.target
            property: "opacity"
            to: 1
            duration: Theme.springEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springEffects
        }

        NumberAnimation {
            objectName: "navArriveScale"
            target: root.target
            property: "scale"
            to: 1
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

        NumberAnimation {
            objectName: "navArriveShift"
            target: root.target
            property: "shift"
            to: 0
            duration: root.travel === 0 ? 0 : Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

    signal navigated()

    function fadeThrough(action) {
        begin(action, 0);
    }

    function sharedAxisX(action, forward) {
        begin(action, forward ? axisTravel : -axisTravel);
    }

    function forwardBackward(action, forward) {
        begin(action, forward ? axisTravel : -axisTravel);
    }

    function begin(action, distance) {
        if (!target || !app.motion) {
            settle();
            if (action)
                action();

            navigated();
            return ;
        }
        if (running)
            settle();

        travel = distance;
        pending = action;
        active = true;
        leave.start();
    }

    function settle() {
        active = false;
        leave.stop();
        arrive.stop();
        if (target) {
            target.opacity = 1;
            target.scale = 1;
            target.shift = 0;
        }
    }

    function swap() {
        const action = pending;
        pending = null;
        if (action)
            action();

        navigated();
    }

}

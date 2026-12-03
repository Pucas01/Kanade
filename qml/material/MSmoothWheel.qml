
import QtQuick

Item {
    id: root

    property Flickable flick: null
    property real step: 260
    property int duration: Theme.springSlowEffectsMs
    readonly property bool vertical: flick !== null && flick.contentHeight > flick.height
    readonly property bool horizontal: flick !== null && flick.contentWidth > flick.width
    property real targetY: 0
    property real targetX: 0

    function clampY(value) {
        return Math.max(flick.originY, Math.min(value, flick.originY + flick.contentHeight - flick.height));
    }

    function clampX(value) {
        return Math.max(flick.originX, Math.min(value, flick.originX + flick.contentWidth - flick.width));
    }

    function moveNow(deltaY, deltaX) {
        if (flick === null)
            return false;

        glideY.stop();
        glideX.stop();
        let handled = false;
        if (deltaY !== 0 && vertical) {
            flick.contentY = clampY(flick.contentY - deltaY);
            handled = true;
        }
        if (deltaX !== 0 && horizontal) {
            flick.contentX = clampX(flick.contentX - deltaX);
            handled = true;
        }
        return handled;
    }

    function glideBy(deltaY, deltaX) {
        if (flick === null)
            return false;

        let handled = false;
        if (deltaY !== 0 && vertical) {
            if (!glideY.running)
                targetY = flick.contentY;

            targetY = clampY(targetY - deltaY);
            if (targetY !== flick.contentY) {
                glideY.to = targetY;
                glideY.restart();
                handled = true;
            }
        }
        if (deltaX !== 0 && horizontal) {
            if (!glideX.running)
                targetX = flick.contentX;

            targetX = clampX(targetX - deltaX);
            if (targetX !== flick.contentX) {
                glideX.to = targetX;
                glideX.restart();
                handled = true;
            }
        }
        return handled;
    }

    objectName: "smoothWheel"
    onFlickChanged: if (flick) parent = flick
    Component.onCompleted: {
        if (flick)
            return ;
        let candidate = parent
        while (candidate && !("flickableDirection" in candidate))
            candidate = candidate.parent
        if (candidate)
            flick = candidate
    }
    x: 0
    y: 0
    width: flick ? flick.width : 0
    height: flick ? flick.height : 0
    z: 9999

    NumberAnimation {
        id: glideY

        target: root.flick
        property: "contentY"
        duration: root.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.springSlowEffects
    }

    NumberAnimation {
        id: glideX

        target: root.flick
        property: "contentX"
        duration: root.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.springSlowEffects
    }

    WheelHandler {
        id: wheel

        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (event) => {
            const notchesY = event.angleDelta.y / 120;
            const notchesX = event.angleDelta.x / 120;
            const notched = Number.isInteger(notchesY) && Number.isInteger(notchesX) && (notchesY !== 0 || notchesX !== 0);
            if (!notched && (event.pixelDelta.x !== 0 || event.pixelDelta.y !== 0)) {
                event.accepted = root.moveNow(event.pixelDelta.y, event.pixelDelta.x);
                return ;
            }
            const shifted = (event.modifiers & Qt.ShiftModifier) && notchesX === 0;
            event.accepted = shifted ? root.glideBy(0, notchesY * root.step) : root.glideBy(notchesY * root.step, notchesX * root.step);
        }
    }

    Connections {
        function onDragStarted() {
            glideY.stop();
            glideX.stop();
        }

        target: root.flick
    }

}

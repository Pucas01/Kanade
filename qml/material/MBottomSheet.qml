
import QtQuick
import QtQuick.Controls

Item {
    id: sheet

    property bool open: false
    property real peek: 0.6
    property bool modal: false
    default property alias content: body.data
    property Item returnFocusItem: null
    property bool focusPending: false
    property bool focusInside: false
    property bool shown: false
    readonly property real restingY: sheet.shown ? Math.max(0, parent.height - height) : parent.height
    property real drag: 0

    signal closed()

    function focusableItems(root, result) {
        for (const child of root.children) {
            if (!child.visible || !child.enabled)
                continue;

            if (child.activeFocusOnTab && child.width > 0 && child.height > 0)
                result.push(child);

            focusableItems(child, result);
        }
    }

    function ownsFocus() {
        const window = sheet.Window.window;
        for (let item = window ? window.activeFocusItem : null; item; item = item.parent) if (item === sheet) {
            return true;
        }
        return false;
    }

    function owningList(item) {
        for (let part = item ? item.parent : null; part && part !== sheet; part = part.parent) if (part.stepFrom !== undefined && part.enter !== undefined && part.inUnit(item)) {
            return part;
        }
        return null;
    }

    function moveFocus(backward) {
        const focus = sheet.Window.window.activeFocusItem;
        const list = owningList(focus);
        if (list && list.stepFrom(focus, !backward))
            return ;

        const items = [];
        focusableItems(body, items);
        if (!items.length) {
            sheet.forceActiveFocus();
            return ;
        }
        const places = [];
        for (const item of items) {
            const place = owningList(item) || item;
            if (places.indexOf(place) < 0)
                places.push(place);

        }
        const current = places.indexOf(list || focus);
        const next = places[(current + (backward ? places.length - 1 : 1)) % places.length];
        if (next.stepFrom !== undefined && next.enter(!backward))
            return ;

        next.forceActiveFocus(backward ? Qt.BacktabFocusReason : Qt.TabFocusReason);
    }

    function focusFirst() {
        if (!focusPending || !open || !visible)
            return ;

        const items = [];
        focusableItems(body, items);
        if (!items.length) {
            sheet.forceActiveFocus(Qt.PopupFocusReason);
            focusInside = ownsFocus();
            return ;
        }
        focusPending = false;
        items[0].forceActiveFocus(Qt.PopupFocusReason);
        focusInside = ownsFocus();
    }

    function dismiss() {
        if (open) {
            open = false;
            closed();
        }
    }

    function chooseSpring(showing) {
        sheetMotion.duration = showing ? Theme.springSpatialMs : Theme.springFastEffectsMs;
        sheetMotion.easing.bezierCurve = showing ? Theme.springSpatial : Theme.springFastEffects;
    }

    z: 30
    anchors.left: parent ? parent.left : undefined
    anchors.right: parent ? parent.right : undefined
    height: Math.round(parent ? parent.height * peek : 0)
    y: restingY + drag
    visible: y < (parent ? parent.height : 0)
    onVisibleChanged: {
        if (visible && focusPending) {
            Qt.callLater(() => {
            return focusFirst();
        });
        }
    }
    Component.onCompleted: {
        chooseSpring(open);
        shown = open;
    }
    onOpenChanged: {
        chooseSpring(open);
        shown = open;
        drag = 0;
        if (open && modal) {
            returnFocusItem = sheet.Window.window.activeFocusItem;
            focusPending = true;
            Qt.callLater(() => {
                return focusFirst();
            });
        } else if (!open && returnFocusItem) {
            focusPending = false;
            focusInside = false;
            const previous = returnFocusItem;
            returnFocusItem = null;
            Qt.callLater(() => {
                if (previous.visible && previous.enabled)
                    previous.forceActiveFocus(Qt.PopupFocusReason);

            });
        } else if (!open) {
            focusPending = false;
            focusInside = false;
        }
    }

    Connections {
        function onActiveFocusItemChanged() {
            sheet.focusInside = sheet.ownsFocus();
        }

        target: sheet.Window.window
    }

    Item {
        parent: sheet.parent
        objectName: "bottomSheetScrimHost"
        anchors.fill: parent
        z: sheet.z - 1
        visible: sheet.modal && (sheet.open || scrim.opacity > 0)

        Rectangle {
            id: scrim

            objectName: "bottomSheetScrim"
            anchors.fill: parent
            color: Theme.scrimColor()
            opacity: sheet.open ? 1 : 0
            Accessible.role: Accessible.Button
            Accessible.name: "Close sheet"
            Accessible.onPressAction: sheet.dismiss()

            TapHandler {
                onTapped: sheet.dismiss()
            }

            Behavior on opacity {
                NumberAnimation {
                    objectName: "bottomSheetScrimFade"
                    duration: Theme.springEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springEffects
                }

            }

        }

    }

    Shortcut {
        sequence: "Tab"
        enabled: sheet.modal && sheet.open && sheet.visible && sheet.focusInside
        onActivated: sheet.moveFocus(false)
    }

    Shortcut {
        sequence: "Shift+Tab"
        enabled: sheet.modal && sheet.open && sheet.visible && sheet.focusInside
        onActivated: sheet.moveFocus(true)
    }

    Shortcut {
        sequence: "Escape"
        enabled: sheet.modal && sheet.open && sheet.visible && sheet.focusInside
        onActivated: sheet.dismiss()
    }

    Rectangle {
        objectName: "bottomSheetSurface"
        anchors.fill: parent
        color: Theme.surfaceLow
        topLeftRadius: Theme.shapeExtraLarge
        topRightRadius: Theme.shapeExtraLarge

        MElevation {
            anchors.fill: parent
            radius: Theme.shapeExtraLarge
            level: 1
        }

        Item {
            id: handle

            objectName: "bottomSheetHandle"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            width: 48
            height: 48

            Rectangle {
                anchors.centerIn: parent
                width: 32
                height: 4
                radius: Theme.shapeFull(height)
                color: Theme.muted
            }

            DragHandler {
                id: grab

                target: null
                xAxis.enabled: false
                onActiveTranslationChanged: {
                    if (active) {
                        sheet.drag = Math.max(0, activeTranslation.y);
                    }
                }
                onActiveChanged: {
                    if (!active) {
                        if (sheet.drag > sheet.height / 3)
                            sheet.dismiss();

                        sheet.drag = 0;
                    }
                }
            }

        }

        Item {
            id: body

            anchors.fill: parent
            anchors.topMargin: handle.height
        }

    }

    Behavior on y {
        enabled: app.motion && !grab.active

        NumberAnimation {
            id: sheetMotion

            objectName: "bottomSheetMotion"
            easing.type: Easing.BezierSpline
        }

    }

}

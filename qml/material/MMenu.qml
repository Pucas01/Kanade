
import QtQuick
import QtQuick.Controls

Menu {

    id: menu

    readonly property real minimumWidth: 112
    readonly property real maximumWidth: 280
    property real widestItem: 0
    property bool alignToAnchorEnd: false
    property Item anchorItem: null
    property var pointAt: null

    function restyle() {
        for (let i = 0; i < menu.count; ++i) {
            const item = menu.itemAt(i);
            if (!item || item.firstInRun === undefined)
                continue;

            item.firstInRun = i === 0;
            item.lastInRun = i === menu.count - 1;
        }
    }

    function measure() {
        let widest = 0;
        for (let i = 0; i < menu.count; ++i) {
            const item = menu.itemAt(i);
            if (!item || !item.visible || item.leadingSpace === undefined)
                continue;

            labelMetrics.text = item.text;
            let w = item.leftPadding + item.leadingSpace + labelMetrics.advanceWidth + item.rightPadding;
            if (item.shortcut) {
                shortcutMetrics.text = item.shortcut;
                w += item.shortcutGap + shortcutMetrics.advanceWidth;
            }
            widest = Math.max(widest, w);
        }
        widestItem = Math.ceil(widest);
    }

    function openUnder(anchor, point) {
        anchorItem = anchor;
        pointAt = point || null;
        alignToAnchorEnd = !point;
        open();
    }

    function pivotFor(ax, ay, aw, ah) {
        function third(f) {
            return f < 1 / 3 ? 0 : f > 2 / 3 ? 2 : 1;
        }

        function axis(start, size, anchorStart, anchorSize) {
            if (start >= anchorStart + anchorSize)
                return 0;

            if (start + size <= anchorStart)
                return 2;

            if (size <= 0)
                return 0;

            return third(((Math.max(anchorStart, start) + Math.min(anchorStart + anchorSize, start + size)) / 2 - start) / size);
        }

        const origins = [[Item.TopLeft, Item.Top, Item.TopRight], [Item.Left, Item.Center, Item.Right], [Item.BottomLeft, Item.Bottom, Item.BottomRight]];
        return origins[axis(y, height, ay, ah)][axis(x, width, ax, aw)];
    }

    onCountChanged: Qt.callLater(restyle)
    Component.onCompleted: restyle()
    onAboutToShow: {
        measure();
        if (pointAt && anchorItem && parent) {
            const q = anchorItem.mapToItem(parent, pointAt.x, pointAt.y);
            x = q.x;
            y = q.y;
        } else if (alignToAnchorEnd && anchorItem && parent) {
            const p = anchorItem.mapToItem(parent, anchorItem.width, anchorItem.height);
            x = p.x - width;
            y = p.y;
        }
    }
    width: Math.max(minimumWidth, Math.min(maximumWidth, widestItem))
    padding: 0
    topPadding: 2
    bottomPadding: 2
    leftMargin: 8
    rightMargin: 8
    topMargin: 48
    bottomMargin: 48
    height: Math.min(implicitHeight, Math.max(100, (Overlay.overlay ? Overlay.overlay.height : 600) - topMargin - bottomMargin))
    transformOrigin: {
        const anchor = anchorItem || parent;
        if (!anchor || !parent)
            return Item.Top;

        const r = anchor === parent ? Qt.rect(0, 0, anchor.width, anchor.height) : anchor.mapToItem(parent, 0, 0, anchor.width, anchor.height);
        return pivotFor(r.x, r.y, r.width, r.height);
    }

    TextMetrics {
        id: labelMetrics

        font.family: Theme.fontFamily
        font.pixelSize: Theme.bodyLarge
        font.weight: Theme.weightFor(false, false, Theme.bodyLarge, "bodyLarge")
        font.letterSpacing: Theme.trackingFor(Theme.bodyLarge, false, "bodyLarge", false)
    }

    TextMetrics {
        id: shortcutMetrics

        font.family: Theme.fontFamily
        font.pixelSize: Theme.labelSmall
        font.weight: Theme.weightFor(false, true, Theme.labelSmall, "labelSmall")
        font.letterSpacing: Theme.trackingFor(Theme.labelSmall, true, "labelSmall", false)
    }

    delegate: MMenuItem {
    }

    contentItem: ListView {
        MSmoothWheel {}
        implicitHeight: contentHeight
        spacing: 0
        model: menu.contentModel
        currentIndex: menu.currentIndex
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0

        ScrollBar.vertical: MScrollBar {
            objectName: "menuScrollBar"
        }

    }

    background: Rectangle {
        color: Theme.surfaceLow
        radius: Theme.shapeLarge

        MElevation {
            anchors.fill: parent
            radius: parent.radius
            level: 2
        }

    }

    enter: Transition {
        NumberAnimation {
            property: "scale"
            from: 0.8
            to: 1
            duration: Theme.springFastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastSpatial
        }

        NumberAnimation {
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

    exit: Transition {
        NumberAnimation {
            property: "scale"
            to: 0.8
            duration: Theme.springFastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastSpatial
        }

        NumberAnimation {
            property: "opacity"
            to: 0
            duration: Theme.springFastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastEffects
        }

    }

}

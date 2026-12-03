
import QtQuick

Row {
    id: group

    property string size: "small"
    property real expandedRatio: 0.15
    readonly property real compressionLimit: 24
    readonly property var buttons: {
        const found = [];
        for (let i = 0; i < children.length; ++i) {
            const child = children[i];
            if (child.visible && child.groupPress !== undefined)
                found.push(child);

        }
        return found;
    }

    function layoutWidths() {
        const list = buttons;
        const growth = list.map(() => {
            return 0;
        });
        for (let i = 0; i < list.length; ++i) {
            const press = list[i].groupPress;
            if (press === 0 || list.length < 2)
                continue;

            const width = Math.round(list[i].sizedSquareWidth);
            if (i > 0 && i < list.length - 1) {
                const each = press * Math.min(group.expandedRatio * width / 2, group.compressionLimit);
                growth[i - 1] -= each;
                growth[i + 1] -= each;
                growth[i] += 2 * each;
            } else {
                const all = press * Math.min(group.expandedRatio * width, group.compressionLimit);
                growth[i === 0 ? 1 : i - 1] -= all;
                growth[i] += all;
            }
        }
        for (let i = 0; i < list.length; ++i) list[i].groupExpansion = growth[i]
    }

    objectName: "buttonGroup"
    spacing: ({
        "xsmall": 18,
        "small": 12,
        "medium": 8,
        "large": 8,
        "xlarge": 8
    })[size] || 12
    onButtonsChanged: layoutWidths()
    Component.onCompleted: {
        for (let i = 0; i < children.length; ++i) if (children[i].groupPress !== undefined) {
            children[i].grouped = true;
            pressTracker.createObject(group, {
                "button": children[i]
            });
        }
    }

    Component {
        id: pressMotion

        NumberAnimation {
            objectName: "buttonGroupPressMotion"
            property: "groupPress"
            duration: Theme.springFastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springFastSpatial
        }

    }

    Component {
        id: pressTracker

        QtObject {
            required property Item button
            property bool releasing: false
            readonly property NumberAnimation motion: pressMotion.createObject(this, {
                "target": button
            })
            readonly property Connections
            watch: Connections {
                function onDownChanged() {
                    if (button.down)
                        run(1);
                    else if (button.groupPress >= 0.75 || Theme.springFastSpatialMs <= 0)
                        run(0);
                    else
                        releasing = true;
                }

                function onGroupPressChanged() {
                    if (releasing && button.groupPress >= 0.75)
                        run(0);

                    group.layoutWidths();
                }

                target: button
            }

            function run(to) {
                releasing = false;
                motion.stop();
                if (Theme.springFastSpatialMs <= 0) {
                    button.groupPress = to;
                    return ;
                }
                motion.from = button.groupPress;
                motion.to = to;
                motion.start();
            }

        }

    }

}


import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: bar

    property var actions: []
    property real spacing: 4
    property real itemWidth: 48
    readonly property var live: actions.filter((a) => {
        return a.visible !== false;
    })
    readonly property real fullWidth: live.length ? live.reduce((sum, a) => {
        return sum + slotWidth(a);
    }, 0) + (live.length - 1) * spacing : 0
    readonly property int roomFor: {
        let used = 0, held = 0;
        for (let i = 0; i < live.length; ++i) {
            used += (held ? spacing : 0) + slotWidth(live[i]);
            if (used > width)
                break;

            ++held;
        }
        return held;
    }
    readonly property bool overflowing: roomFor < live.length
    readonly property int shownCount: {
        if (!overflowing)
            return live.length;

        let used = itemWidth, held = 0;
        for (let i = 0; i < live.length; ++i) {
            used += spacing + slotWidth(live[i]);
            if (used > width)
                break;

            ++held;
        }
        return held;
    }
    readonly property var hidden: live.slice(shownCount)

    function slotWidth(action) {
        return action.text ? metrics.advanceWidth(action.text) + 36 + (action.symbol ? 32 : 0) : itemWidth;
    }

    implicitWidth: fullWidth
    implicitHeight: itemWidth
    Layout.maximumWidth: fullWidth
    Layout.minimumWidth: live.length ? itemWidth : 0

    FontMetrics {
        id: metrics

        font.family: Theme.fontFamily
        font.pixelSize: Theme.labelLarge
        font.weight: Font.Medium
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: bar.spacing

        Repeater {
            model: bar.live.slice(0, bar.shownCount)

            delegate: MButton {
                required property var modelData

                objectName: modelData.name || ("appBarAction_" + modelData.key)
                symbol: modelData.symbol || ""
                text: modelData.text || ""
                tip: modelData.tip || modelData.label
                enabled: modelData.enabled !== false
                ambientInk: Theme.muted
                toggle: modelData.toggle === true
                selected: modelData.checked === true
                onClicked: modelData.trigger()
            }

        }

        MButton {
            id: overflowButton

            objectName: "appBarOverflow"
            visible: bar.overflowing
            symbol: "more"
            ambientInk: Theme.muted
            tip: "More actions"
            selected: overflowMenu.opened
            onClicked: overflowMenu.popup(overflowButton, 0, overflowButton.height)
        }

    }

    MMenu {
        id: overflowMenu

        objectName: "appBarOverflowMenu"

        Repeater {
            model: bar.hidden

            delegate: MMenuItem {
                required property var modelData

                objectName: "appBarMenuAction_" + modelData.key
                text: modelData.label || ""
                symbol: modelData.symbol || ""
                enabled: modelData.enabled !== false
                checkable: modelData.toggle === true
                checked: modelData.checked === true
                onTriggered: modelData.trigger()
            }

        }

    }

}
